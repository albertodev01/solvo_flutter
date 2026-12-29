// The output of this program is what it prints.
// ignore_for_file: avoid_print

import 'dart:io';

import 'package:path/path.dart' as p;

/// The sources of the application to check.
const _libPath = 'apps/solvo_app/lib';

/// How the imports of the application start.
const _packagePrefix = 'package:solvo_app/';

/// The layers that the files of each layer can import, besides their own.
///
/// The files directly inside `lib/` start the application: they can import
/// every layer, and only they can import each other.
const _allowedLayers = {
  'app': {'features', 'core', 'l10n'},
  'features': {'core', 'l10n'},
  'core': {'l10n'},
  'l10n': <String>{},
};

/// A program that checks the imports between the layers of the application.
///
/// The files in `lib/` must follow these rules:
///
/// - `app` imports `features`, which import `core`, and never the other way
///   around;
/// - a feature doesn't import another feature;
/// - a file in `app` or `core` doesn't import a barrel file that exports it.
///
/// Without them, the files end up depending on each other in a cycle. Every
/// problem found is listed, and the program exits with code 1 if there is at
/// least one, which makes it suitable for CI.
///
/// Run from workspace root: `fvm dart run tools/import_checks.dart`
void main() {
  final files = Directory(_libPath)
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => p.extension(file.path) == '.dart')
      .toList();
  final sources = {
    for (final file in files)
      p.posix.joinAll(p.split(p.relative(file.path, from: _libPath))): file
          .readAsStringSync(),
  };

  final problems =
      sources.keys.expand((path) => _problemsOf(path, sources)).toList()
        ..sort();

  if (problems.isNotEmpty) {
    print(' !! ERROR: some imports in $_libPath break the rules');
    for (final problem in problems) {
      print('    - $problem');
    }
    exit(1);
  }

  print(' ✓ the imports of ${sources.length} files are correct');
}

/// Describes what is wrong with the imports and the exports of the file at
/// [path], which is relative to `lib/` like the keys of [sources].
Iterable<String> _problemsOf(String path, Map<String, String> sources) sync* {
  final layer = _layerOf(path);
  if (layer != null && !_allowedLayers.containsKey(layer)) {
    yield '$path: "$layer" is not a known layer';
    return;
  }

  for (final target in _targetsOf(path, sources[path]!)) {
    final targetLayer = _layerOf(target);

    if (layer != null &&
        layer != targetLayer &&
        !_allowedLayers[layer]!.contains(targetLayer)) {
      yield '$path: "$layer" must not import $target';
    } else if (layer == 'features' &&
        targetLayer == 'features' &&
        _featureOf(path) != _featureOf(target)) {
      yield '$path: a feature must not import another one, $target';
    } else if ((layer == 'app' || layer == 'core') &&
        _exportsOf(target, sources[target] ?? '').contains(path)) {
      yield '$path: must not import $target, which exports it';
    }
  }
}

/// The first folder of [path], or null for a file directly inside `lib/`.
String? _layerOf(String path) {
  final segments = p.posix.split(path);
  return segments.length == 1 ? null : segments.first;
}

/// The name of the feature that the file at [path] belongs to.
String _featureOf(String path) => p.posix.split(path)[1];

/// The files of the application that the one at [path] imports or exports.
Iterable<String> _targetsOf(String path, String source) =>
    _directivesOf('import|export', path, source);

/// The files of the application that the one at [path] exports.
Iterable<String> _exportsOf(String path, String source) =>
    _directivesOf('export', path, source);

/// The files of the application in the directives of [source] that match
/// [keywords]. Other packages and the Dart libraries are ignored.
Iterable<String> _directivesOf(String keywords, String path, String source) {
  return RegExp('^(?:$keywords)\\s+[\'"]([^\'"]+)[\'"]', multiLine: true)
      .allMatches(source)
      .map((match) => match.group(1)!)
      .where((uri) => uri.startsWith(_packagePrefix) || !uri.contains(':'))
      .map(
        (uri) => uri.startsWith(_packagePrefix)
            ? uri.substring(_packagePrefix.length)
            : p.posix.normalize(p.posix.join(p.posix.dirname(path), uri)),
      );
}
