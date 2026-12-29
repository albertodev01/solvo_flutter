import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

import '../utils/polynomials.dart';

void main() {
  // (x - 1)²(x² + 4).
  const repeated = ['1', '-2', '5', '-8', '4'];

  group('PolynomialSolution', () {
    test('supports value equality', () {
      expect(solvePolynomial(), equals(solvePolynomial()));
      expect(solvePolynomial(), isNot(solvePolynomial(repeated)));
    });

    test('props are correct', () {
      final solution = solvePolynomial();

      expect(solution.props, [
        solution.coefficients,
        solution.roots,
        solution.derivative,
        solution.discriminant,
        solution.plot,
      ]);
    });

    test('has no discriminant and no plot by default', () {
      // A constant would never run the constructor, which coverage counts.
      // ignore: prefer_const_constructors
      final solution = PolynomialSolution(
        coefficients: const [Complex.fromReal(1), Complex.zero()],
        roots: const [],
        derivative: const [Complex.fromReal(1)],
      );

      expect(solution.discriminant, isNull);
      expect(solution.discriminantText, isNull);
      expect(solution.plot, isNull);
    });

    test('has values that are not rounded', () {
      final solution = solvePolynomial(const ['3', '1/3', '-2']);

      expect(solution.degree, 2);
      expect(solution.coefficients, const [
        Complex.fromReal(3),
        Complex.fromReal(1 / 3),
        Complex.fromReal(-2),
      ]);
      expect(solution.derivative, const [
        Complex.fromReal(6),
        Complex.fromReal(1 / 3),
      ]);
      expect(solution.discriminant?.real, closeTo(1 / 9 + 24, 1e-12));
    });

    test('formats the values', () {
      final solution = solvePolynomial(repeated);

      expect(solution.equationText, 'x⁴ - 2x³ + 5x² - 8x + 4 = 0');
      expect(solution.derivativeText, '4x³ - 6x² + 10x - 8');
      expect(solution.discriminantText, '0');
      expect(
        solution.factorsText.replaceAll('\u00A0', ' ').replaceAll('\u2060', ''),
        '(x - 1)²(x² + 4)',
      );
    });

    test('counts repeated roots', () {
      final solution = solvePolynomial(repeated);

      expect(solution.realCount, 2);
      expect(solution.complexCount, 2);
    });

    test('has the roots in one line', () {
      expect(solvePolynomial().summary, '-2, 1, 3');
      expect(solvePolynomial(repeated).summary, '1 (×2), 2i, -2i');
    });
  });
}
