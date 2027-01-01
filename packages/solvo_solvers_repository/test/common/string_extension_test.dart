import 'dart:math' as math;

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  group('StringExtension', () {
    test('toExpression keeps what is already valid', () {
      expect('2e^(-x^2)'.toExpression(), '2e^(-x^2)');
      expect('0.5x + 1.25'.toExpression(), '0.5x + 1.25');
    });

    test('toExpression removes the spaces around the text', () {
      expect(' x + 1 '.toExpression(), 'x + 1');
    });

    test('toExpression replaces typographic signs', () {
      expect('x – 1'.toExpression(), 'x - 1');
      expect('x − 1'.toExpression(), 'x - 1');
      expect('2×x·3 ÷ 4'.toExpression(), '2*x*3 / 4');
      expect('2π'.toExpression(), '2pi');
    });

    test('toExpression completes decimals', () {
      expect('.5x + .25'.toExpression(), '0.5x + 0.25');
      expect('1,5x'.toExpression(), '1.5x');
    });

    test('hasAmbiguousComma finds what can be a thousands separator', () {
      for (final text in [
        '1,000',
        '-12,345',
        '999,999',
        '12,500,000',
        '1,000.5',
        '2x + 1,000',
        '1,000x',
        'sin(3,142)',
      ]) {
        expect(text.hasAmbiguousComma, isTrue, reason: text);
      }
    });

    test('hasAmbiguousComma ignores what is only a decimal separator', () {
      for (final text in [
        '1000',
        '1.000',
        '1,5',
        '1,25',
        '1,0000',
        '0,125',
        '1234,567',
        ',125',
      ]) {
        expect(text.hasAmbiguousComma, isFalse, reason: text);
      }
    });

    test('nothing reads a number with an ambiguous comma', () {
      for (final text in ['1,000', '12,500,000', '1,5 + 1,000']) {
        expect(text.toNumber(), isNull, reason: text);
        expect(text.toComplex(), isNull, reason: text);
        expect(text.toCellValue(), isNull, reason: text);
        expect(text.toTolerance(), isNull, reason: text);
        expect(ExpressionEvaluator.tryParse(text), isNull, reason: text);
      }
      expect('1,000+2i'.toComplex(), isNull);
      expect(ExpressionEvaluator.tryParse('1,000x'), isNull);
    });

    test('isTooLong is true only above the limit', () {
      expect(('1' * maxExpressionLength).isTooLong, isFalse);
      expect(('1' * (maxExpressionLength + 1)).isTooLong, isTrue);
    });

    test('nothing reads a text that is too long', () {
      // The second one would overflow the stack of the parser.
      for (final text in [
        '1'.padLeft(maxExpressionLength + 1, '0'),
        '${'(' * 20000}1${')' * 20000}',
      ]) {
        expect(text.toNumber(), isNull);
        expect(text.toComplex(), isNull);
        expect(text.toCellValue(), isNull);
        expect(text.toTolerance(), isNull);
      }
    });

    test('reads the deepest expression within the limit', () {
      const depth = (maxExpressionLength - 1) ~/ 2;
      final text = '${'(' * depth}1${')' * depth}';

      expect(text.toNumber(), 1);
      expect(text.toComplex(), const Complex(1, 0));
      expect(('(' * maxExpressionLength).toNumber(), isNull);
    });

    test('toNumber reads decimals with a comma or a point', () {
      expect('1.000'.toNumber(), 1);
      expect('0,125'.toNumber(), 0.125);
      expect('1234,567'.toNumber(), 1234.567);
      expect('1.000,5'.toNumber(), isNull);
    });

    test('toExpression replaces the bars of absolute values', () {
      expect('2|x - 1| + |x|'.toExpression(), '2abs(x - 1) + abs(x)');
      expect('|x'.toExpression(), '|x');
    });

    test('toNumber reads numbers and expressions', () {
      expect('-1,5'.toNumber(), -1.5);
      expect('1e-3'.toNumber(), 0.001);
      expect(' π/2 '.toNumber(), math.pi / 2);
    });

    test('toNumber returns null for what is not a finite number', () {
      for (final text in ['', 'x', '2x', 'foo', '1/0', 'ln(-1)']) {
        expect(text.toNumber(), isNull, reason: text);
      }
    });

    test('toComplex reads complex numbers', () {
      expect('3+2i'.toComplex(), const Complex(3, 2));
      expect(' 1/2 − ,5i '.toComplex(), const Complex(0.5, -0.5));
      expect('-i'.toComplex(), const Complex(0, -1));
    });

    test('toComplex reads the same real numbers as toNumber', () {
      expect('-2'.toComplex(), const Complex(-2, 0));
      expect('π/2'.toComplex(), const Complex(math.pi / 2, 0));
      expect('sqrt(4)'.toComplex(), const Complex(2, 0));
    });

    test('toComplex returns null for what is not a finite number', () {
      for (final text in ['', '3+', 'x', '1/0', '1e400', '1+1e400i']) {
        expect(text.toComplex(), isNull, reason: text);
      }
    });

    test('toCellValue reads empty cells as zero', () {
      expect(''.toCellValue(), const Complex.zero());
      expect('  '.toCellValue(), const Complex.zero());
      expect('3+2i'.toCellValue(), const Complex(3, 2));
    });

    test('toCellValue returns null for what a matrix can not have', () {
      expect('1e50'.toCellValue(), const Complex.fromReal(maxCellValue));
      for (final text in ['x', '3+', '1e51', '-1e51i']) {
        expect(text.toCellValue(), isNull, reason: text);
      }
    });

    test('toTolerance only reads positive numbers', () {
      expect('1e-10'.toTolerance(), 1e-10);
      expect('0,01'.toTolerance(), 0.01);
      for (final text in ['', '0', '-1', 'x']) {
        expect(text.toTolerance(), isNull, reason: text);
      }
    });

    test('toMaxSteps only reads whole numbers up to the limit', () {
      expect('1'.toMaxSteps(), 1);
      expect(' 100 '.toMaxSteps(), maxStepsLimit);
      for (final text in ['', '0', '-1', '1.5', '101', 'x']) {
        expect(text.toMaxSteps(), isNull, reason: text);
      }
    });

    test('toMathText writes products and pi by hand', () {
      expect(' x * sin(x) '.toMathText(), 'x·sin(x)');
      expect('2*pi + 1'.toMathText(), '2·π + 1');
    });
  });
}
