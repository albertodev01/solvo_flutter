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
      expect(solution.reliableRules, IntegrationRule.values.toSet());
    });

    test('finds the part of the plane with the area', () {
      final above = solve('x^2 + 1', '1', '2').bounds;
      expect((above.left, above.right), (1, 2));
      expect((above.bottom, above.top), (0, 5));

      final below = solve('-x', '0', '3').bounds;
      expect((below.bottom, below.top), (-3, 0));
    });

    test('finds a narrow peak in a wide interval', () {
      final bounds = solve('e^(-x^2)', '-100', '100').bounds;

      expect(bounds.top, closeTo(1, 0.01));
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

    test('keeps a small integral that is not a rounding error', () {
      final values = solve('x + 1e-10', '-1', '1').values;

      expect(values.values, everyElement(closeTo(2e-10, 1e-14)));
    });

    test('leaves out the rules without a finite result', () {
      final solution = solve('1/x', '-1', '1');

      expect(solution.values.keys, [IntegrationRule.midpoint]);
      expect(solution.reliableRules, isEmpty);
    });

    test('has no result where the function is undefined', () {
      final solution = solve('ln(x)', '-2', '-1');

      expect(solution.values, isEmpty);
      expect(solution.reliableRules, isEmpty);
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

        expect(solution.reliableRules, isEmpty, reason: reason);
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

    test('trusts only the adaptive rule when the others are far from it', () {
      for (final (function, lower, upper, expected) in const [
        ('sin(x)^2', '0', '100', 50.2183),
        ('e^(-x)', '0', '1000', 1.0),
        // The other rules only look at the points where it is zero.
        ('sin(32*pi*x)^2', '0', '1', 0.5),
      ]) {
        final solution = solve(function, lower, upper);
        final reason = '$function from $lower to $upper';

        expect(
          solution.reliableRules,
          {IntegrationRule.adaptive},
          reason: reason,
        );
        expect(
          solution.values[IntegrationRule.adaptive],
          closeTo(expected, 1e-4),
          reason: reason,
        );
      }
    });

    test('trusts no rule when the adaptive one misses a narrow peak', () {
      final solution = solve('e^(-x^2)', '-1000', '1000');

      expect(solution.values, hasLength(IntegrationRule.values.length));
      expect(solution.reliableRules, isEmpty);
    });

    test('trusts the other rules only with enough intervals', () {
      const others = [IntegrationRule.midpoint, IntegrationRule.trapezoid];
      final few = solve('x^2', '0', '3', intervals: 2);
      final many = solve('x^2', '0', '3');

      expect(others.map(few.isReliableFor), everyElement(isFalse));
      expect(others.map(many.isReliableFor), everyElement(isTrue));
    });

    test('trusts every rule when the integral is zero', () {
      for (final (function, lower, upper) in const [
        ('0', '0', '1'),
        ('x', '1', '1'),
        ('x^3', '-2', '2'),
        ('sin(x)', '0', '2pi'),
      ]) {
        expect(
          solve(function, lower, upper).reliableRules,
          IntegrationRule.values.toSet(),
          reason: '$function from $lower to $upper',
        );
      }
    });

    test('trusts the same rules when the bounds are swapped', () {
      expect(
        solve('x * sin(x)', 'pi', '0').reliableRules,
        IntegrationRule.values.toSet(),
      );
      expect(
        solve('sin(x)^2', '100', '0').reliableRules,
        {IntegrationRule.adaptive},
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
