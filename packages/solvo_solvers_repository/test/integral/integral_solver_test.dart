// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'dart:math' as math;

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  final solver = IntegralSolver();

  IntegralSolution solve(
    String function,
    String lower,
    String upper, {
    int intervals = 32,
  }) {
    final integral = DefiniteIntegral.tryParse(
      functionText: function,
      lowerText: lower,
      upperText: upper,
    )!;
    return solver.solve(integral, intervals: intervals);
  }

  group('IntegralSolver', () {
    test('calculates the integral with every rule', () {
      final solution = solve('x * sin(x)', '0', 'pi');

      expect(solution.intervals, 32);
      expect(
        IntegrationRule.values.map(solution.valueOf),
        ['3.1415942768', '3.142854657', '3.1390689509', '3.1415926536'],
      );
      expect(solution.isReliable, isTrue);
    });

    test('finds the part of the plane with the area', () {
      final above = solve('x^2 + 1', '1', '2').bounds;
      expect((above.left, above.right), (1, 2));
      expect((above.bottom, above.top), (0, 5));

      final below = solve('-x', '0', '3').bounds;
      expect((below.bottom, below.top), (-3, 0));
    });

    test('changes sign when the bounds are swapped', () {
      final solution = solve('x', '2', '0');

      expect(solution.values.values, everyElement(closeTo(-2, 1e-9)));
      expect((solution.bounds.left, solution.bounds.right), (0, 2));
    });

    test('is zero when the bounds are equal', () {
      expect(solve('x', '1', '1').values.values, everyElement(0));
    });

    test('removes rounding errors', () {
      final values = solve('sin(x)', '0', '2pi').values;

      expect(values, hasLength(IntegrationRule.values.length));
      expect(values.values, everyElement(0));
    });

    test('leaves out the rules without a finite result', () {
      final solution = solve('1/x', '-1', '1');

      expect(solution.values.keys, [IntegrationRule.midpoint]);
      expect(solution.isReliable, isFalse);
    });

    test('has no result where the function is undefined', () {
      final solution = solve('ln(x)', '-2', '-1');

      expect(solution.values, isEmpty);
      expect((solution.bounds.bottom, solution.bounds.top), (0, 0));
    });

    test('skips the adaptive rule for too many oscillations', () {
      for (final (function, lower, upper) in const [
        ('sin(x)', '0', '1e5'),
        ('sin(x)', '0', '1e7'),
        ('sin(x)', '0', '2^20 * pi'),
        // These oscillate faster and faster, so samples can't count how often.
        ('sin(e^x)', '0', '15'),
        ('sin(1/x^2)', '0.001', '1'),
      ]) {
        final solution = solve(function, lower, upper);
        final reason = '$function from $lower to $upper';

        expect(solution.isReliable, isFalse, reason: reason);
        expect(solution.values, hasLength(3), reason: reason);
      }
    });

    test('does not take rounding errors for oscillations', () {
      final solution = solve('sin(x)^2 + cos(x)^2', '0', '100');

      expect(
        solution.values[IntegrationRule.adaptive],
        closeTo(100, 1e-9),
      );
    });

    test('uses the given number of intervals', () {
      final solution = solve('e^x', '0', '1', intervals: 2);

      expect(solution.intervals, 2);
      expect(
        solution.values[IntegrationRule.trapezoid],
        closeTo((1 + 2 * math.exp(0.5) + math.e) / 4, 1e-12),
      );
    });
  });
}
