import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_equations_painter/src/axis/axis.dart';

void main() {
  group('formatAxisLabel', () {
    test('uses no decimals for steps of 1 or more', () {
      expect(formatAxisLabel(5, 5), '5');
      expect(formatAxisLabel(-20, 10), '-20');
      expect(formatAxisLabel(1000000, 100000), '1000000');
    });

    test('uses enough decimals to tell ticks apart', () {
      expect(formatAxisLabel(1, 0.5), '1.0');
      expect(formatAxisLabel(0.4, 0.2), '0.4');
      expect(formatAxisLabel(0.15, 0.05), '0.15');
      expect(formatAxisLabel(0.1, 0.1), '0.1');
    });

    test('hides floating-point noise', () {
      expect(formatAxisLabel(3 * 0.1, 0.1), '0.3');
    });

    test('never prints negative zero', () {
      const negativeZero = 1 / double.negativeInfinity;

      expect(formatAxisLabel(negativeZero, 1), '0');
      expect(formatAxisLabel(-0.0001, 0.1), '0.0');
    });

    test('caps the decimals for tiny steps', () {
      expect(formatAxisLabel(0, 1e-30), '0.${'0' * 20}');
    });

    test('uses no decimals for invalid steps', () {
      expect(formatAxisLabel(2, double.nan), '2');
      expect(formatAxisLabel(2, -1), '2');
    });

    test('returns an empty label for invalid values', () {
      expect(formatAxisLabel(double.nan, 1), '');
      expect(formatAxisLabel(double.infinity, 1), '');
    });
  });
}
