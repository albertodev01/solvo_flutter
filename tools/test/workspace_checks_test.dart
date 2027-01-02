import 'package:test/test.dart';

import 'utils/sandbox.dart';

void main() {
  const appPath = 'apps/first_app';
  const packagePath = 'packages/first_package';
  const examplePath = '$packagePath/example';

  late Sandbox sandbox;

  void writePubspec({
    List<String> workspace = const [appPath, packagePath, examplePath],
    List<String> apps = const ['first_app', 'first_example'],
    List<String> packages = const ['first_package'],
  }) {
    sandbox.write('pubspec.yaml', '''
name: workspace
workspace:
${workspace.map((path) => '  - $path').join('\n')}

melos:
  scripts:
    test-apps:
      packageFilters:
        scope: [${apps.join(', ')}]
    test-packages:
      packageFilters:
        scope: [${packages.join(', ')}]
''');
  }

  void writeWorkflow(String name, Map<String, String> projects) {
    final matrix = projects.entries.map(
      (project) => '{name: ${project.key}, folder: ${project.value}}',
    );

    sandbox.write('.github/workflows/solvo_${name}_ci.yaml', '''
jobs:
  verify_$name:
    strategy:
      matrix:
        include: [${matrix.join(', ')}]
''');
  }

  // A workspace without problems: each test adds one.
  setUp(() {
    sandbox = Sandbox()
      ..write('$appPath/pubspec.yaml', 'name: first_app')
      ..write('$appPath/README.md', '')
      ..write('$packagePath/pubspec.yaml', 'name: first_package')
      ..write('$packagePath/README.md', '')
      ..write('$examplePath/pubspec.yaml', 'name: first_example')
      ..write('apps/README.md', '| `first_app` |')
      ..write('packages/README.md', '| `first_package` |');
    writePubspec();
    writeWorkflow('apps', {'first_app': appPath, 'first_example': examplePath});
    writeWorkflow('packages', {'first_package': packagePath});
  });
  tearDown(() => sandbox.delete());

  Future<void> expectProblem(List<String> problem) async {
    final (:exitCode, :output) = await sandbox.run('workspace_checks');

    expect(exitCode, 1, reason: output);
    expect(output, stringContainsInOrder(problem));
  }

  group('workspace_checks', () {
    test('passes when everything lists every project', () async {
      // Flutter copies the source of the plugins there.
      sandbox.write('$appPath/build/plugin/pubspec.yaml', 'name: plugin');

      final (:exitCode, :output) = await sandbox.run('workspace_checks');

      expect(exitCode, 0, reason: output);
      expect(output, contains('Good job!'));
    });

    test('finds a project missing from the workspace', () async {
      writePubspec(workspace: [appPath, packagePath]);

      await expectProblem(['out of sync', 'Missing', examplePath]);
    });

    test('finds a project of the workspace that does not exist', () async {
      writePubspec(
        workspace: [appPath, packagePath, examplePath, 'packages/old'],
      );

      await expectProblem(['out of sync', 'Extra', 'packages/old']);
    });

    test('finds a project missing from the README of its folder', () async {
      sandbox.write('packages/README.md', '');

      await expectProblem(['"first_package" is missing from packages/README']);
    });

    test('finds a project without a README', () async {
      sandbox
        ..write('apps/other/main.dart', '')
        ..write('apps/README.md', '| `first_app` |\n| `other` |');

      await expectProblem(['"other" is missing a README.md file']);
    });

    test('finds an app that the CI does not test', () async {
      writeWorkflow('apps', {'first_app': appPath});

      await expectProblem(['"verify_apps" matrix', 'Missing', examplePath]);
    });

    test('finds a package with the wrong folder in the CI', () async {
      writeWorkflow('packages', {'first_package': 'packages/other'});

      await expectProblem([
        '"verify_packages" matrix',
        'Missing',
        'first_package ($packagePath)',
        'Extra',
        'first_package (packages/other)',
      ]);
    });

    test('finds a package that melos does not test', () async {
      writePubspec(packages: []);

      await expectProblem(['"test-packages"', 'Missing', 'first_package']);
    });
  });
}
