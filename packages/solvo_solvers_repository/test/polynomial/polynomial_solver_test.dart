// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'dart:math' as math;

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  final solver = PolynomialSolver();

  PolynomialSolution? solve(List<double> coefficients) {
    return solver.solve(coefficients.map(Complex.fromReal).toList());
  }

  List<String> rootsOf(List<double> coefficients) {
    return solve(coefficients)!.roots
        .map(
          (root) => root.multiplicity == 1
              ? root.shortText
              : '${root.shortText} ${root.multiplicityText}',
        )
        .toList();
  }

  group('PolynomialSolver', () {
    test('solves the example of the design', () {
      final solution = solve([1, -2, -5, 6])!;

      expect(solution.equationText, 'x³ - 2x² - 5x + 6 = 0');
      expect(solution.summary, '-2, 1, 3');
      expect(solution.discriminantText, '900');
      expect(solution.derivativeText, '3x² - 4x - 5');
      expect(
        solution.factorsText.replaceAll('\u00A0', ' ').replaceAll('\u2060', ''),
        '(x + 2)(x - 1)(x - 3)',
      );
    });

    test('has no discriminant for linear equations', () {
      final solution = solve([2, -3])!;

      expect(solution.roots.single.text, 'x₁ = 1.5');
      expect(solution.discriminant, isNull);
    });

    test('puts real roots first, then conjugate pairs', () {
      expect(rootsOf([1, 0, 0, 0, 0, 0, -1]), [
        'x₁ = -1',
        'x₂ = 1',
        'x₃ = -0.5 + 0.866025i',
        'x₄ = -0.5 - 0.866025i',
        'x₅ = 0.5 + 0.866025i',
        'x₆ = 0.5 - 0.866025i',
      ]);
    });

    test('joins repeated roots despite rounding errors', () {
      expect(rootsOf([1, -5, 10, -10, 5, -1]), [
        'x₁ = 1 ×5',
      ]);
      expect(rootsOf([1, -0.2, 0.01]), ['x₁ = 0.1 ×2']);
      expect(rootsOf([1, 0, 2, 0, 1]), ['x₁ = i ×2', 'x₃ = -i ×2']);
      expect(rootsOf([1, 0, 0, 0]), ['x₁ = 0 ×3']);
      expect(solve([1, -0.2, 0.01])!.discriminant, const Complex.zero());
    });

    test('finds roots that are exactly zero', () {
      expect(rootsOf([4, 2, -7, 0]), [
        'x₁ = -1.59629',
        'x₂ = 0',
        'x₃ = 1.09629',
      ]);
      expect(rootsOf([1, -1, 0, 0]), ['x₁ = 0 ×2', 'x₃ = 1']);
    });

    test('keeps roots that are close but different', () {
      expect(rootsOf([1, -2, 0.99999999]), ['x₁ = 0.9999', 'x₂ = 1.0001']);
    });

    test('solves equations with complex coefficients, without a plot', () {
      final solution = solver.solve(const [
        Complex(1, 0),
        Complex(0, -3),
        Complex(-2, 0),
      ])!;

      expect(solution.roots.map((root) => root.text), [
        'x₁ = 2i',
        'x₂ = i',
      ]);
      expect(solution.plot, isNull);
    });

    test('returns null rather than wrong roots', () {
      expect(solve([1e308, 1e308, 1e308]), isNull);
      expect(solve([1e200, 1, 1e-200]), isNull);
    });

    test('leaves out a discriminant that is too large', () {
      final solution = solve([1e60, 0, 0, 0, 0, -1e60])!;

      expect(solution.discriminant, isNull);
      expect(solution.discriminantText, missingValue);
    });

    test('finds every root of random equations', () {
      const maxDegree = 8;
      final random = math.Random(1);

      for (var degree = 1; degree <= maxDegree; degree++) {
        for (var i = 0; i < 100; i++) {
          final coefficients = [
            1.0 + random.nextInt(9),
            ...List.generate(degree, (_) => random.nextInt(41) - 20.0),
          ];
          final solution = solve(coefficients);

          expect(solution, isNotNull, reason: '$coefficients');
          expect(
            solution!.realCount + solution.complexCount,
            degree,
            reason: '$coefficients',
          );
        }
      }
    });
  });

  group('PolynomialSolver plots', () {
    test('frame the roots, the peaks and the valleys', () {
      final PolynomialPlot(:bounds, :roots, :coefficients) = solve(
        [1, -2, -5, 6],
      )!.plot!;

      expect(coefficients, [1, -2, -5, 6]);
      expect(roots, hasLength(3));
      expect(bounds.left, closeTo(-3.5, 1e-9));
      expect(bounds.right, closeTo(4.5, 1e-9));
      // The valley is at about -4.1 and the peak at about 8.2.
      expect(bounds.bottom, inInclusiveRange(-8, -7));
      expect(bounds.top, inInclusiveRange(11, 12));
    });

    test('mark only the real roots', () {
      final plot = solve([1, 0, 0, -1])!.plot!;

      expect(plot.roots.single.text, 'x₁ = 1');
    });

    test('have some height when every point is on the x axis', () {
      for (final coefficients in [
        [1.0, 0.0],
        [1.0, -6.0, 9.0],
        [1.0, -0.2, 0.01],
      ]) {
        final bounds = solve(coefficients)!.plot!.bounds;

        expect(
          bounds.top - bounds.bottom,
          greaterThan(0.5),
          reason: '$coefficients',
        );
        expect(bounds.bottom, lessThan(0));
        expect(bounds.top, greaterThan(0));
      }
    });

    test('are left out when the values are too large', () {
      expect(solve([1e300, -1e310 / 1e2])?.plot, isNull);
    });
  });
}
