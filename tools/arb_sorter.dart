// The output of this program is what it prints.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// A program that sorts the keys of every ARB file inside a folder.
///
/// Global `@@` entries (such as `@@locale`) stay at the top in their original
/// order, messages follow in alphabetical order, and each `@key` metadata
/// entry is placed right after its message. The folder is searched
/// recursively, skipping hidden directories such as `.dart_tool`.
///
/// With `--check`, no file is written: the program lists the files that are
/// not sorted or not formatted (two-space indent and a trailing newline), and
/// exits with code 1 if there is at least one, which makes it suitable for CI.
///
/// Run from workspace root:
/// `fvm dart run tools/arb_sorter.dart [--check] <folder>`
void main(List<String> arguments) {
  final check = arguments.contains('--check');
  final folders = arguments.where((argument) => argument != '--check');

  if (folders.length != 1) {
    print('Usage: dart run tools/arb_sorter.dart [--check] <folder>');
    exit(64);
  }

  final folder = Directory(folders.single);
  if (!folder.existsSync()) {
    print(' !! ERROR: "${folder.path}" does not exist');
    exit(1);
  }

  final arbFiles = _findArbFiles(folder);
  final fixes = arbFiles.map(_fixFor).nonNulls.toList();

  if (fixes.isEmpty) {
    print(' - ${arbFiles.length} ARB files are sorted!');
    return;
  }

  if (check) {
    print(' - ERROR: ${fixes.length} ARB files are not sorted or formatted:');
    for (final (:file, :isSorted, content: _) in fixes) {
      final problem = isSorted
          ? 'not formatted (indentation or trailing newline)'
          : 'not sorted';
      print('    - ${file.path}: $problem');
    }
    final script = p.relative(Platform.script.toFilePath());
    print(' - Run "dart run $script ${folder.path}" to fix.');
    exit(1);
  }

  for (final (:file, isSorted: _, :content) in fixes) {
    file.writeAsStringSync(content);
    print(' - Sorted ${file.path}');
  }
}

/// An ARB file whose text differs from its canonical `content`.
///
/// `isSorted` tells whether its keys are already in canonical order, in
/// which case only the formatting differs.
typedef _Fix = ({File file, bool isSorted, String content});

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

/// Returns how to bring [file] to its sorted content, formatted with a
/// two-space indent and a trailing newline, or `null` if it already matches.
///
/// Comparing with the raw file text, rather than the key order alone, also
/// catches files with a different indentation or a missing trailing newline.
_Fix? _fixFor(File file) {
  final text = file.readAsStringSync();
  final decoded = jsonDecode(text);
  if (decoded is! Map<String, dynamic>) {
    print(' - ERROR: ${file.path} does not contain a JSON object');
    exit(1);
  }

  final sorted = _sortArb(decoded, path: file.path);
  final content = '${const JsonEncoder.withIndent('  ').convert(sorted)}\n';
  if (content == text) {
    return null;
  }

  return (
    file: file,
    isSorted: _haveSameOrder(decoded.keys, sorted.keys),
    content: content,
  );
}

/// Whether [a] and [b] contain the same keys in the same order.
bool _haveSameOrder(Iterable<String> a, Iterable<String> b) {
  final aKeys = a.toList();
  final bKeys = b.toList();
  if (aKeys.length != bKeys.length) {
    return false;
  }

  for (var i = 0; i < aKeys.length; i++) {
    if (aKeys[i] != bKeys[i]) {
      return false;
    }
  }
  return true;
}

/// Returns a copy of [arb] with its entries in canonical order.
///
/// Metadata whose message no longer exists is kept at the end, so that
/// sorting never deletes content, and reported so that it can be cleaned up.
Map<String, dynamic> _sortArb(
  Map<String, dynamic> arb, {
  required String path,
}) {
  final globals = arb.keys.where((key) => key.startsWith('@@'));
  final messages = arb.keys.where((key) => !key.startsWith('@')).toList()
    ..sort();
  final orphans =
      arb.keys
          .where(
            (key) =>
                key.startsWith('@') &&
                !key.startsWith('@@') &&
                !arb.containsKey(key.substring(1)),
          )
          .toList()
        ..sort();

  for (final orphan in orphans) {
    print(' - WARNING: "$orphan" in $path has no matching message');
  }

  return {
    for (final key in globals) key: arb[key],
    for (final key in messages) ...{
      key: arb[key],
      if (arb.containsKey('@$key')) '@$key': arb['@$key'],
    },
    for (final key in orphans) key: arb[key],
  };
}
