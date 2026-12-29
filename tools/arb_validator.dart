// The output of this program is what it prints.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// A program that validates the ARB files inside a folder against their
/// English template.
///
/// ARB files are grouped by the directory that holds them, and every group
/// must:
///
/// - contain exactly one English file, recognised by `"@@locale": "en"` or
///   by an `_en.arb` suffix;
/// - have, in every other file, exactly the same messages as the English file;
/// - give every English message a matching `@` entry with a non-empty
///   `description` (the `value` message needs a `@value` entry, for example).
///
/// The other languages don't need the `@` entries, because Flutter only reads
/// them from the template.
///
/// The folder is searched recursively, skipping hidden directories such as
/// `.dart_tool`. Every problem found is listed, and the program exits with
/// code 1 if there is at least one, which makes it suitable for CI.
///
/// Run from workspace root:
/// `fvm dart run tools/arb_validator.dart <folder>`
void main(List<String> arguments) {
  if (arguments.length != 1) {
    print('Usage: dart run tools/arb_validator.dart <folder>');
    exit(64);
  }

  final folder = Directory(arguments.single);
  if (!folder.existsSync()) {
    print(' !! ERROR: "${folder.path}" does not exist');
    exit(1);
  }

  final arbFiles = _findArbFiles(folder);
  if (arbFiles.isEmpty) {
    print(' - ERROR: "${folder.path}" does not contain any ARB file');
    exit(1);
  }

  final groups = <String, List<_Arb>>{};
  for (final file in arbFiles) {
    (groups[p.dirname(file.path)] ??= []).add(_readArb(file));
  }

  final problems = <String, List<String>>{
    for (final MapEntry(key: directory, value: arbs) in groups.entries)
      ..._validateGroup(directory, arbs),
  }..removeWhere((_, problems) => problems.isEmpty);

  if (problems.isEmpty) {
    print(' - ${arbFiles.length} ARB files are valid!');
    return;
  }

  for (final MapEntry(key: path, value: messages) in problems.entries) {
    print(' - ERROR: $path');
    for (final message in messages) {
      print('    - $message');
    }
  }
  exit(1);
}

/// The decoded content of an ARB file, along with its path.
typedef _Arb = ({String path, Map<String, dynamic> content});

/// Returns every `.arb` file under [folder], ordered by path.
List<File> _findArbFiles(Directory folder) {
  final results = <File>[];

  void walk(Directory directory) {
    for (final entity in directory.listSync()) {
      if (p.basename(entity.path).startsWith('.')) {
        continue;
      }

      if (entity is Directory) {
        walk(entity);
      } else if (entity is File && p.extension(entity.path) == '.arb') {
        results.add(entity);
      }
    }
  }

  walk(folder);
  return results..sort((a, b) => a.path.compareTo(b.path));
}

/// Reads and decodes [file], exiting with an error if it does not contain a
/// JSON object.
_Arb _readArb(File file) {
  final decoded = jsonDecode(file.readAsStringSync());
  if (decoded is! Map<String, dynamic>) {
    print(' - ERROR: ${file.path} does not contain a JSON object');
    exit(1);
  }

  return (path: file.path, content: decoded);
}

/// Returns the problems found in the ARB files of [directory], keyed by the
/// path they refer to.
Map<String, List<String>> _validateGroup(String directory, List<_Arb> arbs) {
  final englishArbs = arbs.where(_isEnglish).toList();
  if (englishArbs.isEmpty) {
    return {
      directory: ['there is no English (en) ARB file'],
    };
  }

  if (englishArbs.length > 1) {
    final names = englishArbs.map((arb) => p.basename(arb.path)).join(', ');
    return {
      directory: ['there are ${englishArbs.length} English ARB files: $names'],
    };
  }

  final english = englishArbs.single;
  return {
    for (final arb in arbs)
      arb.path: [
        if (arb == english)
          ..._missingDescriptions(arb)
        else
          ..._compareWithEnglish(arb, english),
      ],
  };
}

/// Whether [arb] is the English template of its group.
bool _isEnglish(_Arb arb) =>
    arb.content['@@locale'] == 'en' ||
    p.basenameWithoutExtension(arb.path).endsWith('_en');

/// Returns the differences in keys between [arb] and [english].
///
/// A missing `@` entry is not a problem, because only the English file must
/// describe its messages. One that the English file doesn't have is, because
/// it belongs to a message that was renamed or deleted.
List<String> _compareWithEnglish(_Arb arb, _Arb english) {
  final keys = arb.content.keys.toSet();
  final englishKeys = english.content.keys.toSet();
  final missingKeys =
      englishKeys.difference(keys).where((key) => !_isMetadata(key)).toList()
        ..sort();
  final extraKeys = keys.difference(englishKeys).toList()..sort();

  return [
    if (missingKeys.isNotEmpty)
      'has ${missingKeys.length} missing keys: ${missingKeys.join(', ')}',
    if (extraKeys.isNotEmpty)
      'has keys that are not in the English file: ${extraKeys.join(', ')}',
  ];
}

/// Whether [key] is the `@` entry of a message, rather than a message or a
/// global `@@` entry.
bool _isMetadata(String key) => key.startsWith('@') && !key.startsWith('@@');

/// Returns a problem for every message of [arb] whose `@` entry is missing
/// or has no description.
List<String> _missingDescriptions(_Arb arb) {
  final messages = arb.content.keys.where((key) => !key.startsWith('@'));

  return messages
      .map((key) => _metadataProblem(arb.content, key))
      .nonNulls
      .toList();
}

/// Returns why the `@` entry of the [key] message in [content] is invalid,
/// or `null` if it has a non-empty description.
String? _metadataProblem(Map<String, dynamic> content, String key) {
  final metadata = content['@$key'];
  if (metadata is! Map<String, dynamic>) {
    return '"$key" has no "@$key" entry';
  }

  final description = metadata['description'];
  if (description is! String || description.trim().isEmpty) {
    return '"@$key" has no description';
  }

  return null;
}
