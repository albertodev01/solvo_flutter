import 'dart:io';

import 'package:path/path.dart' as p;

/// What a program printed, and its exit code.
typedef ToolResult = ({int exitCode, String output});

/// A temporary folder where a program of `tools/` runs as a separate process,
/// because the programs print their results and end with `exit`.
///
/// Create it in `setUp` and call [delete] in `tearDown`. The tests must run
/// from the workspace root.
class Sandbox {
  /// Creates the temporary folder.
  new() : _folder = Directory.systemTemp.createTempSync('solvo_tools_');

  final Directory _folder;

  /// Writes [content] to the file at [path], creating its folders.
  void write(String path, String content) {
    File(p.join(_folder.path, path))
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  /// Reads the file at [path].
  String read(String path) {
    return File(p.join(_folder.path, path)).readAsStringSync();
  }

  /// Runs `tools/<name>.dart` from the temporary folder.
  Future<ToolResult> run(
    String name, [
    List<String> arguments = const [],
  ]) async {
    final result = await Process.run(
      Platform.resolvedExecutable,
      [p.absolute('tools', '$name.dart'), ...arguments],
      workingDirectory: _folder.path,
    );

    return (
      exitCode: result.exitCode,
      output: '${result.stdout}${result.stderr}',
    );
  }

  /// Deletes the temporary folder.
  void delete() => _folder.deleteSync(recursive: true);
}
