import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_equations_painter/src/axis/axis.dart';

void main() {
  group('niceStep', () {
    final cases = {
      0.03: 0.05,
      0.7: 1.0,
      1.0: 1.0,
      1.2: 2.0,
      2.0: 2.0,
      3.0: 5.0,
      5.0: 5.0,
      7.0: 10.0,
      1000.0: 1000.0,
      1234.0: 2000.0,
    };

    for (final MapEntry(key: raw, value: nice) in cases.entries) {
      test('rounds $raw up to $nice', () {
        expect(niceStep(raw), closeTo(nice, nice * 1e-12));
      });
    }

    test('returns 1 for invalid steps', () {
      expect(niceStep(0), 1);
      expect(niceStep(-3), 1);
      expect(niceStep(double.nan), 1);
      expect(niceStep(double.infinity), 1);
    });
  });

  group('tickValues', () {
    test('returns the multiples of step within the range', () {
      expect(tickValues(min: -1.5, max: 2.2, step: 1), [-1, 0, 1, 2]);
    });

    test('includes both ends when they are multiples', () {
      expect(tickValues(min: -10, max: 10, step: 5), [-10, -5, 0, 5, 10]);
    });

    test('never returns negative zero', () {
      final ticks = tickValues(min: -0.5, max: 0.5, step: 0.5);

      expect(ticks[1], 0);
      expect(ticks[1].isNegative, isFalse);
    });

    test('returns nothing for invalid arguments', () {
      expect(tickValues(min: double.nan, max: 1, step: 1), isEmpty);
      expect(tickValues(min: 0, max: double.infinity, step: 1), isEmpty);
      expect(tickValues(min: 0, max: 1, step: 0), isEmpty);
      expect(tickValues(min: 0, max: 1, step: double.nan), isEmpty);
      expect(tickValues(min: 1, max: 0, step: 1), isEmpty);
    });

    test('returns at most maxTickCount values', () {
      expect(
        tickValues(min: 0, max: 1000000000, step: 1),
        hasLength(maxTickCount),
      );
    });
  });
}
