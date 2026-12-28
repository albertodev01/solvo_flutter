import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';

import '../../../utils/polynomials.dart';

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
        solution.equation,
        solution.roots,
        solution.derivative,
        solution.factors,
        solution.discriminant,
        solution.plot,
      ]);
    });

    test('has no discriminant and no plot by default', () {
      // A constant would never run the constructor, which coverage counts.
      // ignore: prefer_const_constructors
      final solution = PolynomialSolution(
        equation: 'x = 0',
        roots: const [],
        derivative: '1',
        factors: 'x',
      );

      expect(solution.discriminant, isNull);
      expect(solution.plot, isNull);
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
