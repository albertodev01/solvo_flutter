// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'dart:math' as math;

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  // The largest one that the application allows.
  const maxDegree = 8;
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

  /// Multiplies `x - root` for each of the [roots].
  List<double> coefficientsOf(List<int> roots) {
    return roots.fold([1], (coefficients, root) {
      return List.generate(coefficients.length + 1, (index) {
        final same = index < coefficients.length ? coefficients[index] : 0.0;
        final previous = index > 0 ? coefficients[index - 1] : 0.0;
        return same - root * previous;
      });
    });
  }

  /// The size of the polynomial at [x], relative to the size of its terms.
  double relativeValue(List<double> coefficients, Complex x) {
    var value = const Complex.zero();
    var size = 0.0;
    for (final coefficient in coefficients) {
      value = value * x + Complex.fromReal(coefficient);
      size = size * x.abs() + coefficient.abs();
    }
    return size == 0 ? 0 : value.abs() / size;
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

    test('joins repeated roots among other ones', () {
      // (x - 1)²(x - 2)(x - 3)(x - 4)
      final solution = solve([1, -11, 45, -85, 74, -24])!;
      expect(solution.summary, '1 (×2), 2, 3, 4');
      expect(solution.discriminant, const Complex.zero());

      // (x - 1)³(x - 2)³
      expect(rootsOf([1, -9, 33, -63, 66, -36, 8]), [
        'x₁ = 1 ×3',
        'x₄ = 2 ×3',
      ]);

      // (x + 1)⁵(x + 3)(x + 2)(x - 3)
      expect(rootsOf([1, 7, 11, -33, -155, -259, -223, -99, -18]), [
        'x₁ = -3',
        'x₂ = -2',
        'x₃ = -1 ×5',
        'x₈ = 3',
      ]);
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
      // (x + 1.8)(x + 1.799)(x + 1.798)
      expect(rootsOf([1, 5.397, 9.709202, 5.8222836]), [
        'x₁ = -1.8',
        'x₂ = -1.799',
        'x₃ = -1.798',
      ]);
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

    test('finds values that are roots of random equations', () {
      final random = math.Random(1);

      for (var degree = 1; degree <= maxDegree; degree++) {
        for (var i = 0; i < 100; i++) {
          final coefficients = [
            1.0 + random.nextInt(9),
            ...List.generate(degree, (_) => random.nextInt(41) - 20.0),
          ];
          final roots = solve(coefficients)!.roots;

          expect(
            roots.map((root) => root.multiplicity).reduce((a, b) => a + b),
            degree,
            reason: '$coefficients',
          );
          for (final root in roots) {
            expect(
              relativeValue(coefficients, root.value),
              lessThan(1e-9),
              reason: '$coefficients at ${root.value}',
            );
          }
        }
      }
    });

    test('finds the random roots that equations are made from', () {
      final random = math.Random(1);

      for (var degree = 1; degree <= maxDegree; degree++) {
        for (var i = 0; i < 200; i++) {
          // With so few values, most of the equations have repeated roots.
          final expected = List.generate(degree, (_) => random.nextInt(7) - 3)
            ..sort();
          final roots = solve(coefficientsOf(expected))!.roots;

          expect(
            roots.expand(
              (root) => List.filled(root.multiplicity, root.value.format()),
            ),
            expected.map((root) => '$root'),
            reason: '$expected',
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
