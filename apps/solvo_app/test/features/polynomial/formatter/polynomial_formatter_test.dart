import 'package:equations/equations.dart' show Complex;
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';

void main() {
  List<Complex> real(List<double> values) {
    return values.map(Complex.fromReal).toList();
  }

  group('formatPolynomial', () {
    test('leaves out zeros and ones', () {
      expect(formatPolynomial(real([1, -2, -5, 6])), 'x³ - 2x² - 5x + 6');
      expect(formatPolynomial(real([-1, 0, 1])), '-x² + 1');
      expect(formatPolynomial(real([1, 1])), 'x + 1');
      expect(formatPolynomial(real([0, 0])), '0');
    });

    test('puts complex coefficients in parentheses', () {
      expect(
        formatPolynomial(const [Complex(1, 2), Complex(0, -3), Complex(0, 1)]),
        '(1 + 2i)x² - 3ix + i',
      );
    });

    test('shows unknown coefficients as question marks', () {
      expect(
        formatPolynomial(const [null, Complex(0, 0), Complex(2, 0), null]),
        '?x³ + 2x + ?',
      );
    });

    test('keeps the digits of what was typed', () {
      expect(formatPolynomial(real([1234.5678, 0])), '1234.5678x');
    });
  });

  group('formatPower', () {
    test('writes x to the given power', () {
      expect([0, 1, 2, 8].map(formatPower), ['', 'x', 'x²', 'x⁸']);
    });
  });

  group('formatGeneralPolynomial', () {
    test('uses letters up to degree four, then numbered names', () {
      expect(formatGeneralPolynomial(1), 'ax + b');
      expect(formatGeneralPolynomial(4), 'ax⁴ + bx³ + cx² + dx + e');
      expect(formatGeneralPolynomial(8), 'a₈x⁸ + a₇x⁷ + … + a₀');
    });
  });

  group('formatFactors', () {
    String factors(
      List<(Complex, int)> roots, {
      Complex leading = const Complex.fromReal(1),
      bool isReal = true,
    }) {
      return formatFactors(
        leading: leading,
        isReal: isReal,
        roots: roots
            .map(
              (root) => PolynomialRoot(
                value: root.$1,
                index: 1,
                multiplicity: root.$2,
              ),
            )
            .toList(),
      );
    }

    test('writes a factor for each root', () {
      expect(
        factors(
          const [(Complex(-2, 0), 1), (Complex(0, 0), 1), (Complex(1, 0), 2)],
          leading: const Complex.fromReal(-3),
        ),
        '-\u20603(x\u00A0+\u00A02)x(x\u00A0-\u2060\u00A01)²',
      );
    });

    test('joins conjugate roots of a real polynomial', () {
      expect(
        factors(const [(Complex(-1, 2), 1), (Complex(-1, -2), 1)]),
        '(x²\u00A0+\u00A02x\u00A0+\u00A05)',
      );
    });

    test('keeps the roots of a complex polynomial separate', () {
      expect(
        factors(
          const [(Complex(0, 2), 1), (Complex(1, -1), 1)],
          isReal: false,
        ),
        '(x\u00A0-\u2060\u00A02i)(x\u00A0-\u2060\u00A0(1\u00A0-\u2060\u00A0i))',
      );
    });
  });
}
