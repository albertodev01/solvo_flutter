import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';

import '../../../utils/nonlinear.dart';

void main() {
  group('NonlinearEquation', () {
    test('reads what the user typed', () {
      final equation = createEquation(
        function: '2 * x - pi',
        starts: ['pi/2'],
        tolerance: '1e-6',
        maxSteps: ' 20 ',
      );

      expect(equation.evaluator, const ExpressionEvaluator('2 * x - pi'));
      expect(equation.method, RootMethod.newton);
      expect(equation.starts, [math.pi / 2]);
      expect(equation.tolerance, 1e-6);
      expect(equation.maxSteps, 20);
      expect(equation.functionLabel, '2·x - π');
      expect(equation.startLabels, ['π/2']);
    });

    test('is null when any of the texts is not valid', () {
      NonlinearEquation? parse({
        String function = 'x',
        List<String> starts = const ['0', '1'],
        String tolerance = '1e-10',
        String maxSteps = '50',
      }) {
        return NonlinearEquation.tryParse(
          functionText: function,
          method: RootMethod.secant,
          startTexts: starts,
          toleranceText: tolerance,
          maxStepsText: maxSteps,
        );
      }

      expect(parse(), isNotNull);
      expect(parse(function: 'foo('), isNull);
      expect(parse(starts: ['0', '']), isNull);
      expect(parse(tolerance: ''), isNull);
      expect(parse(maxSteps: ''), isNull);
    });

    test('only accepts positive tolerances', () {
      expect(NonlinearEquation.parseTolerance('1e-10'), 1e-10);
      expect(NonlinearEquation.parseTolerance('0,01'), 0.01);
      for (final text in ['', '0', '-1', 'x']) {
        expect(NonlinearEquation.parseTolerance(text), isNull);
      }
    });

    test('only accepts a whole number of steps up to the limit', () {
      expect(NonlinearEquation.parseMaxSteps('1'), 1);
      expect(NonlinearEquation.parseMaxSteps('100'), 100);
      for (final text in ['', '0', '-1', '1.5', '101', 'x']) {
        expect(NonlinearEquation.parseMaxSteps(text), isNull);
      }
    });

    test('describes the equation with its starting points', () {
      expect(createEquation().label, 'cos(x) - x = 0, x₀ = 2');
      expect(
        createEquation(method: RootMethod.secant, starts: ['0', '1']).label,
        'cos(x) - x = 0, x₀ = 0, x₁ = 1',
      );
      expect(
        createEquation(method: RootMethod.brent, starts: ['0', 'pi']).label,
        'cos(x) - x = 0, [0, π]',
      );
    });

    test('supports value equality', () {
      expect(createEquation(), createEquation());
      expect(createEquation(), isNot(createEquation(maxSteps: '10')));
      expect(createEquation().props, [
        const ExpressionEvaluator('cos(x) - x'),
        RootMethod.newton,
        [2.0],
        1e-10,
        50,
        'cos(x) - x',
        ['2'],
      ]);
    });
  });
}
