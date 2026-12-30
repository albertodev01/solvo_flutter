import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_ui/src/tokens/solvo_durations.dart';

void main() {
  group('SolvoDurations', () {
    test('match the agreed timings', () {
      expect(SolvoDurations.fast, const Duration(milliseconds: 150));
      expect(SolvoDurations.medium, const Duration(milliseconds: 300));
      expect(SolvoDurations.slow, const Duration(milliseconds: 500));
    });
  });

  group('SolvoCurves', () {
    test('every curve starts at 0 and settles at 1', () {
      const curves = [
        SolvoCurves.standard,
        SolvoCurves.emphasized,
        SolvoCurves.bounce,
      ];

      for (final curve in curves) {
        expect(curve.transform(0), 0);
        expect(curve.transform(1), 1);
      }
    });

    test('bounce overshoots before settling', () {
      final samples = List.generate(
        99,
        (index) => SolvoCurves.bounce.transform((index + 1) / 100),
      );

      expect(samples.any((value) => value > 1), isTrue);
    });
  });
}
