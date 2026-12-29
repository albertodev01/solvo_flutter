// The output of this program is what it prints.
// ignore_for_file: avoid_print

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// The CI workflow, its job and the melos test script that cover the apps,
/// including the example apps of the packages.
const _CiConfig _appsCi = (
  workflow: '.github/workflows/solvo_apps_ci.yaml',
  job: 'verify_apps',
  melosScript: 'test-apps',
);

/// The CI workflow, its job and the melos test script that cover the packages.
const _CiConfig _packagesCi = (
  workflow: '.github/workflows/solvo_packages_ci.yaml',
  job: 'verify_packages',
  melosScript: 'test-packages',
);

/// Where a group of projects must be listed to be tested.
typedef _CiConfig = ({String workflow, String job, String melosScript});

/// A program that checks the workspace structure.
///
/// This validates that the workspace section of pubspec.yaml, the READMEs, the
/// GitHub workflows and the melos test scripts match the actual directories in
/// the apps/ and packages/ folders.
///
/// Run from workspace root: `fvm dart run tools/workspace_checks.dart`
void main() {
  print('\n===== SOLVO WORKSPACE CHECKER =====\n');

  final pubspec = File('pubspec.yaml').readAsStringSync();
  final packagePaths = _findPackagePaths('packages');

  // 1. Check that the workspace section matches the directories in apps/ and
  // packages/ folders.
  _checkWorkspaceSection(pubspec: pubspec);

  // 2. Verify that all projects in the apps folder are linked in README.md.
  _checkReadme(folderPath: 'apps');

  // 3. Verify that all projects in the packages folder are linked in README.md.
  _checkReadme(folderPath: 'packages');

  // 4. Verify that all apps, including the example apps of the packages, are
  // tested by the CI and by melos.
  _checkCi(
    pubspec: pubspec,
    paths: [
      ..._findPackagePaths('apps'),
      ...packagePaths.where(_isExample),
    ],
    config: _appsCi,
  );

  // 5. Verify that all packages are tested by the CI and by melos.
  _checkCi(
    pubspec: pubspec,
    paths: packagePaths.where((path) => !_isExample(path)).toList(),
    config: _packagesCi,
  );

  // All good!
  print('\n=== Good job! ===\n');
}

/// Whether [path] is the example app of a package.
bool _isExample(String path) => p.basename(path) == 'example';

/// Returns workspace paths for every directory under [rootFolder] that
/// contains a pubspec.yaml, including nested packages (e.g. example/).
///
/// Hidden and `build/` directories are skipped: Flutter copies the source of
/// plugin dependencies into `build/` (e.g. iOS Swift packages), and those
/// copies are not workspace members.
List<String> _findPackagePaths(String rootFolder) {
  final results = <String>[];

  void walk(Directory directory, String relativePath) {
    for (final entity in directory.listSync()) {
      if (entity is! Directory) {
        continue;
      }

      final name = p.basename(entity.path);
      if (name.startsWith('.') || name == 'build') {
        continue;
      }

      final packagePath = '$relativePath/$name';
      if (File(p.join(entity.path, 'pubspec.yaml')).existsSync()) {
        results.add(packagePath);
      }

      walk(entity, packagePath);
    }
  }

  walk(Directory(rootFolder), rootFolder);
  return results..sort();
}

/// Checks that the workspace section contains all apps and packages.
void _checkWorkspaceSection({required String pubspec}) {
  final allPaths = [
    ..._findPackagePaths('apps'),
    ..._findPackagePaths('packages'),
  ]..sort();

  // Extract workspace section
  final workspacePattern = RegExp(
    r'^workspace:\s*\n((?:\s*-\s*[^\n]+\n?)+)',
    multiLine: true,
  );

  final match = workspacePattern.firstMatch(pubspec);
  if (match == null) {
    print(' !! ERROR: Could not find "workspace:" section in pubspec.yaml');
    exit(1);
  }

  final workspaceContent = match.group(1)!;
  final itemPattern = RegExp(r'-\s*(\S+)');
  final workspaceItems =
      itemPattern.allMatches(workspaceContent).map((m) => m.group(1)!).toList()
        ..sort();

  // Compare
  final missingFromWorkspace = allPaths
      .where((path) => !workspaceItems.contains(path))
      .toList();
  final extraInWorkspace = workspaceItems
      .where((item) => !allPaths.contains(item))
      .toList();

  if (missingFromWorkspace.isNotEmpty || extraInWorkspace.isNotEmpty) {
    print(' !! ERROR: "workspace:" section is out of sync');

    if (missingFromWorkspace.isNotEmpty) {
      print('  Missing from workspace (add these):');
      for (final item in missingFromWorkspace) {
        print('    - $item');
      }
    }

    if (extraInWorkspace.isNotEmpty) {
      print('  Extra in workspace (remove these):');
      for (final item in extraInWorkspace) {
        print('    - $item');
      }
    }

    exit(1);
  }

  print(' ✓ workspace section is correct (${workspaceItems.length} items)');
}

/// Checks that the projects in [paths] are exactly those in the matrix of the
/// CI workflow and in the scope of the melos script of [config].
///
/// Both are explicit lists, so a project missing from them would silently go
/// untested.
void _checkCi({
  required String pubspec,
  required List<String> paths,
  required _CiConfig config,
}) {
  final (:workflow, :job, :melosScript) = config;
  final workflowFile = File(workflow);
  if (!workflowFile.existsSync()) {
    print(' !! ERROR: $workflow file is missing');
    exit(1);
  }

  final matrix = _yamlAt(loadYaml(workflowFile.readAsStringSync()), [
    'jobs',
    job,
    'strategy',
    'matrix',
    'include',
  ]);
  _checkSameProjects(
    source: 'the "$job" matrix of $workflow',
    expected: paths.map((path) => '${_packageName(path)} ($path)'),
    actual: matrix is YamlList ? matrix.map(_matrixProject) : const [],
  );

  final scope = _yamlAt(loadYaml(pubspec), [
    'melos',
    'scripts',
    melosScript,
    'packageFilters',
    'scope',
  ]);
  _checkSameProjects(
    source: 'the scope of the "$melosScript" melos script',
    expected: paths.map(_packageName),
    actual: scope is YamlList ? scope.map((name) => '$name') : const [],
  );

  print(' ✓ $workflow and "$melosScript" are correct (${paths.length} items)');
}

/// Returns the name and the folder of a matrix [entry], in the same format as
/// the expected projects.
String _matrixProject(Object? entry) =>
    '${_yamlAt(entry, ['name'])} (${_yamlAt(entry, ['folder'])})';

/// Checks that every project directly inside [folderPath] has a README.md file
/// and is listed in the one of the folder.
void _checkReadme({required String folderPath}) {
  final readme = File('$folderPath/README.md').readAsStringSync();

  for (final directory in Directory(folderPath).listSync()) {
    if (directory is! Directory) {
      continue;
    }

    // Checks if the README.md file of the folder contains a description of the
    // app or package.
    final directoryName = p.basename(directory.path);
    if (!readme.contains('| `$directoryName`')) {
      print(
        ' !! ERROR: "$directoryName" is missing from $folderPath/README.md',
      );
      exit(1);
    }

    // Checks if the app or package has a README.md file.
    if (!File(p.join(directory.path, 'README.md')).existsSync()) {
      print(' !! ERROR: "$directoryName" is missing a README.md file');
      exit(1);
    }
  }

  print(' ✓ $folderPath/ documentation is correctly configured');
}

/// Exits with an error if [actual], read from [source], doesn't list exactly
/// the [expected] projects.
void _checkSameProjects({
  required String source,
  required Iterable<String> expected,
  required Iterable<String> actual,
}) {
  final missing = expected.toSet().difference(actual.toSet()).toList()..sort();
  final extra = actual.toSet().difference(expected.toSet()).toList()..sort();
  if (missing.isEmpty && extra.isEmpty) {
    return;
  }

  print(' !! ERROR: $source is out of sync');
  if (missing.isNotEmpty) {
    print('  Missing (add these):');
    for (final project in missing) {
      print('    - $project');
    }
  }

  if (extra.isNotEmpty) {
    print('  Extra (remove these):');
    for (final project in extra) {
      print('    - $project');
    }
  }

  exit(1);
}

/// Returns the `name` in the pubspec.yaml of the project at [packagePath].
String _packageName(String packagePath) {
  final pubspec = File(p.join(packagePath, 'pubspec.yaml')).readAsStringSync();
  return '${_yamlAt(loadYaml(pubspec), ['name'])}';
}

/// Returns the value found by following [keys] from [node], or `null` if one of
/// them is missing.
Object? _yamlAt(Object? node, List<String> keys) => keys.fold(
  node,
  (current, key) => current is YamlMap ? current[key] : null,
);
