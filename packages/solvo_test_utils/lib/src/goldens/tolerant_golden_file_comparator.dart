import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// {@template tolerant_golden_file_comparator}
/// A [LocalFileComparator] that passes when at most [maxDifferentPixels]
/// pixels differ from the golden file.
///
/// Different macOS versions anti-alias edges slightly differently, so a golden
/// generated on a developer machine can be a few pixels off on the CI runner.
/// That noise is a handful of pixels whatever the size of the image, which is
/// why the tolerance is a pixel count rather than a percentage. Images of
/// different sizes always fail.
/// {@endtemplate}
class TolerantGoldenFileComparator extends LocalFileComparator {
  /// {@macro tolerant_golden_file_comparator}
  ///
  /// Golden paths are resolved relative to the folder of [testFile].
  new(super.testFile, {this.maxDifferentPixels = defaultMaxDifferentPixels});

  /// The default value of [maxDifferentPixels].
  ///
  /// Enough for anti-aliasing noise (CI has shown differences of 6 and 8
  /// pixels), while a missing label of about 10x10 pixels still fails.
  static const defaultMaxDifferentPixels = 32;

  /// The largest number of pixels that may differ for a golden to pass.
  final int maxDifferentPixels;

  /// Makes golden tests in the current test file use a
  /// [TolerantGoldenFileComparator].
  ///
  /// Call it from `testExecutable` in a package's `test/flutter_test_config.dart`
  /// so every test under `test/` picks it up:
  ///
  /// ```dart
  /// Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  ///   TolerantGoldenFileComparator.use();
  ///   await testMain();
  /// }
  /// ```
  ///
  /// Golden paths keep resolving from the folder `flutter test` chose, so they
  /// work the same when a file runs alone and through `solvo_test_optimizer`.
  /// If [goldenFileComparator] is not a [LocalFileComparator], for example on
  /// the web, it is left unchanged because there are no local files to compare.
  static void use({
    int maxDifferentPixels =
        TolerantGoldenFileComparator.defaultMaxDifferentPixels,
  }) {
    final comparator = goldenFileComparator;

    if (comparator is! LocalFileComparator) {
      return;
    }

    goldenFileComparator = TolerantGoldenFileComparator(
      comparator.basedir.resolve('flutter_test_config.dart'),
      maxDifferentPixels: maxDifferentPixels,
    );
  }

  /// Returns how many pixels differ in [result], or `null` when the images
  /// could not be compared pixel by pixel (for example, different sizes).
  int? _differentPixels(ComparisonResult result) {
    final golden = result.diffs?['masterImage'];

    if (golden == null) {
      return null;
    }

    return (result.diffPercent * golden.width * golden.height).round();
  }

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    final differentPixels = _differentPixels(result);

    if (result.passed ||
        (differentPixels != null && differentPixels <= maxDifferentPixels)) {
      result.dispose();

      return true;
    }

    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();

    throw FlutterError(error);
  }
}
