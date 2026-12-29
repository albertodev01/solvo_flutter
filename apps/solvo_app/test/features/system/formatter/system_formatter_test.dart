import 'package:equations/equations.dart' show Complex;
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/system/system.dart';

void main() {
  const one = Complex.fromReal(1);

  group('formatUnknown', () {
    test('counts from one', () {
      expect(formatUnknown(0), 'x₁');
      expect(formatUnknown(4), 'x₅');
    });
  });

  group('formatSum', () {
    test('writes the sign between the terms', () {
      expect(
        formatSum(const [
          (Complex.fromReal(2), 'x₁'),
          (Complex.fromReal(-3.5), 'x₂'),
          (Complex(0, 2), 'x₃'),
          (Complex(0, -1), 'x₄'),
        ]),
        '2x₁ - 3.5x₂ + 2ix₃ - ix₄',
      );
    });

    test('leaves out the zeros and the ones that multiply something', () {
      expect(
        formatSum([(-one, 'x₁'), (const Complex.zero(), 'x₂'), (one, 'x₃')]),
        '-x₁ + x₃',
      );
      expect(formatSum([(one, ''), (one, 'x₁')]), '1 + x₁');
    });

    test('has parentheses around two parts, unless they come first', () {
      const value = Complex(1, -2);

      expect(formatSum([(value, 'x₁'), (value, '')]), '(1-2i)x₁ + (1-2i)');
      expect(formatSum([(value, ''), (value, 'x₁')]), '1-2i + (1-2i)x₁');
    });

    test('is zero without terms', () {
      expect(formatSum(const []), '0');
      expect(formatSum(const [(Complex.zero(), 'x₁')]), '0');
    });

    test('rounds to the given digits', () {
      const terms = [(Complex.fromReal(1 / 3), 'x₁')];

      expect(formatSum(terms), '0.3333333333x₁');
      expect(formatSum(terms, digits: 4), '0.3333x₁');
    });
  });

  group('formatVector', () {
    test('writes the values between parentheses', () {
      expect(
        formatVector(const [Complex.fromReal(1 / 3), Complex(2, 1)], digits: 3),
        '(0.333, 2+i)',
      );
    });
  });
}
