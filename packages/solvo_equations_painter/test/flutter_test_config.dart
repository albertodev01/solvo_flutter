import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

const _goldenDiffTolerance = 0.0001;

/// Runs every test in `test/` with a golden comparator that tolerates tiny,
/// platform-dependent rendering differences.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final comparator = goldenFileComparator;

  if (comparator is LocalFileComparator) {
    goldenFileComparator = _TolerantGoldenFileComparator(
      comparator.basedir.resolve('flutter_test_config.dart'),
    );
  }

  await testMain();
}

/// A [LocalFileComparator] that passes when fewer than [_goldenDiffTolerance]
/// of the pixels differ.
class _TolerantGoldenFileComparator extends LocalFileComparator {
  new(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );

    if (result.passed || result.diffPercent <= _goldenDiffTolerance) {
      result.dispose();
      return true;
    }

    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();

    throw FlutterError(error);
  }
}
