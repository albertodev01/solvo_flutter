import 'dart:math' as math;

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

import '../utils/nonlinear.dart';

void main() {
  const root = 0.7390851332151607;

  List<String> startsOf(RootMethod method) {
    return method.hasTwoStarts ? ['0', '1'] : ['2'];
  }

  group('NonlinearSolver', () {
    test('finds the same root with every method', () {
      for (final method in RootMethod.values) {
        final solution = solveEquation(
          method: method,
          starts: startsOf(method),
        );

        expect(solution.failure, isNull, reason: method.name);
        expect(solution.root, closeTo(root, 1e-9), reason: method.name);
        expect(solution.guesses.last.x, solution.root, reason: method.name);
      }
    });

    test('finds values where random functions are zero', () {
      final random = math.Random(2);
      final solved = <RootMethod>{};
      int next() => random.nextInt(9) + 1;

      for (var run = 0; run < 60; run++) {
        // They all grow from a negative value at -10 to a positive one at 10.
        final function = switch (run % 3) {
          0 => '${next()}*x^3 + ${next()}*x - ${next()}',
          1 => 'e^(x/${next()}) - ${next()}/9',
          _ => '${next() + 1}*x + sin(x) - ${next()}',
        };
        final evaluator = ExpressionEvaluator.tryParse(function)!;

        for (final method in RootMethod.values) {
          final reason = '${method.name}: $function';
          final solution = solveEquation(
            function: function,
            method: method,
            starts: method.hasTwoStarts ? ['-10', '10'] : ['1'],
            maxSteps: '100',
          );
          final root = solution.root;
          // It always gets there, unlike the other methods.
          if (method == RootMethod.bisection) {
            expect(root, isNotNull, reason: reason);
          }
          if (root != null) {
            solved.add(method);
            expect(evaluator.evaluate(root), closeTo(0, 1e-6), reason: reason);
          }
        }
      }

      expect(solved, RootMethod.values.toSet());
    });

    test('counts the starting points of a sequence from 0', () {
      final newton = solveEquation();
      expect(newton.steps, 4);
      expect(newton.guesses.map((guess) => guess.index), [0, 1, 2, 3, 4]);
      expect(newton.guesses.first.x, 2);
      expect(newton.guesses.first.y, closeTo(math.cos(2) - 2, 1e-12));
      expect(newton.convergence, closeTo(2, 0.01));
      expect(newton.efficiency, closeTo(1.19, 0.01));

      final secant = solveEquation(
        method: RootMethod.secant,
        starts: ['0', '1'],
      );
      expect(secant.guesses, hasLength(secant.steps + 2));
      expect(secant.guesses[1], (index: 1, x: 1.0, y: math.cos(1) - 1));
    });

    test('leaves the ends of an interval out of the guesses', () {
      final solution = solveEquation(
        method: RootMethod.bisection,
        starts: ['0', '1'],
      );

      expect(solution.steps, 34);
      expect(solution.guesses, hasLength(34));
      expect(solution.guesses.first.index, 1);
      expect(solution.guesses.first.x, 0.5);
      expect(solution.startPoints.map((point) => point.x), [0, 1]);
    });

    test('accepts a root found with the last step', () {
      NonlinearSolution bisect(String maxSteps) => solveEquation(
        method: RootMethod.bisection,
        starts: ['0', '1'],
        maxSteps: maxSteps,
      );

      expect(bisect('34').root, isNotNull);

      final failed = bisect('33');
      expect(failed.failure, RootFailure.outOfSteps);
      expect(failed.guesses, hasLength(33));
      expect(failed.convergence, isNaN);
      expect(failed.efficiency, isNaN);
    });

    test('does not look beyond the last step', () {
      NonlinearSolution solve(String maxSteps) => solveEquation(
        function: 'e^x - 1e9',
        starts: ['0'],
        maxSteps: maxSteps,
      );

      // The first step goes so far that the function is infinite there.
      expect(solve('1').failure, RootFailure.outOfSteps);
      expect(solve('2').failure, RootFailure.stopped);
    });

    test('notices when there is no root', () {
      final solution = solveEquation(function: 'x^2 + 1');

      expect(solution.failure, RootFailure.outOfSteps);
      expect(solution.guesses, hasLength(51));
    });

    test('needs no steps when a starting point is a root', () {
      for (final (method, starts, x) in [
        (RootMethod.newton, ['2'], 2.0),
        (RootMethod.secant, ['2', '3'], 2.0),
        (RootMethod.bisection, ['0', '2'], 2.0),
      ]) {
        final solution = solveEquation(
          function: 'x - 2',
          method: method,
          starts: starts,
        );

        expect(solution.root, x);
        expect(solution.steps, 0);
        expect(solution.guesses, [(index: 0, x: x, y: 0.0)]);
      }
    });

    test('needs opposite signs at the ends of an interval', () {
      final solution = solveEquation(
        function: 'x^2 - 2',
        method: RootMethod.brent,
        starts: ['2', '3'],
      );

      expect(solution.failure, RootFailure.sameSign);
      expect(solution.guesses, isEmpty);
    });

    test('stops where the function is undefined or flat', () {
      for (final (function, start) in [
        ('log(x)', '-1'),
        ('sqrt(x) - 2', '100'),
        ('x^2 - 1', '0'),
      ]) {
        final solution = solveEquation(function: function, starts: [start]);

        expect(solution.failure, RootFailure.stopped, reason: function);
        expect(solution.guesses, isEmpty, reason: function);
      }
    });

    test('does not mistake asymptotes and jumps for roots', () {
      for (final (function, starts) in [
        ('1/x', ['-1', '2']),
        ('tan(x)', ['1', '2']),
        ('abs(x)/x', ['-1', '2']),
        ('3*abs(x)/x + 2', ['-1', '2']),
        ('3*abs(x)/x - 2', ['-1', '2']),
      ]) {
        final solution = solveEquation(
          function: function,
          method: RootMethod.bisection,
          starts: starts,
        );

        expect(solution.failure, RootFailure.notZero, reason: function);
        expect(solution.guesses, isNotEmpty, reason: function);
      }
    });

    test('finds the roots of steep, flat and oscillating functions', () {
      for (final (function, starts, expected) in [
        ('1e6 * (x - 1)', ['0', '3'], 1.0),
        ('x^3', ['-1', '2'], 0.0),
        ('sin(1000 * pi * x)', ['0.0005', '0.0016'], 0.001),
        ('e^x - 1e9', ['0', '30'], 9 * math.ln10),
        ('x - 1000000', ['0', '3000000'], 1e6),
      ]) {
        final solution = solveEquation(
          function: function,
          method: RootMethod.bisection,
          starts: starts,
          maxSteps: '100',
        );

        expect(solution.failure, isNull, reason: function);
        expect(solution.root, closeTo(expected, 1e-8), reason: function);
      }
    });

    test('rounds to zero only the roots that are zero', () {
      NonlinearSolution bisect(String function) => solveEquation(
        function: function,
        method: RootMethod.bisection,
        starts: ['-1', '2'],
      );

      expect(bisect('sin(x)').root, 0);
      expect(
        solveEquation(function: 'x - 1e-12', starts: ['1']).root,
        closeTo(1e-12, 1e-15),
      );
    });

    test('accepts an interval smaller than the tolerance', () {
      final solution = solveEquation(
        function: 'x - 1',
        method: RootMethod.bisection,
        starts: ['0', '3'],
        tolerance: '5',
      );

      expect(solution.root, 1.5);
      expect(solution.steps, 1);
    });
  });
}
