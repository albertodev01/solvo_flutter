import 'dart:io';

import 'package:solvo_test_optimizer/solvo_test_optimizer.dart' as lib;

Future<void> main(List<String> args) async {
  final code = await program(args);

  // Flushes the stdout and stderr streams before exiting
  await Future.wait<void>([
    stdout.close(),
    stderr.close(),
  ]);
  exit(code);
}

/// Generates the merged test entrypoint, runs `flutter test` against it with
/// any forwarded args, then deletes the generated file.
///
/// Returns the exit code from `flutter test`, or `1` if generation failed.
Future<int> program(List<String> args) async {
  String? tempFilePath;
  try {
    tempFilePath = await lib.generate();
  } on Object catch (error, stackTrace) {
    stderr
      ..writeln(
        'solvo_test_optimizer failed to generate the optimized file: $error',
      )
      ..writeln(stackTrace);
    return 1;
  }

  try {
    final process = await Process.start(
      'flutter',
      ['test', tempFilePath, ...args],
      mode: ProcessStartMode.inheritStdio,
    );
    return await process.exitCode;
  } finally {
    final file = File(tempFilePath);
    if (file.existsSync()) {
      try {
        file.deleteSync();
      } on Object catch (e) {
        stderr.writeln('Could not delete $tempFilePath: $e');
      }
    }
  }
}
