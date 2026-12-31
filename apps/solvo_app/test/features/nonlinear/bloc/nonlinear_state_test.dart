// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/nonlinear.dart';

void main() {
  final solution = solveEquation();
  final texts = {
    NonlinearField.function: 'x',
    NonlinearField.firstStart: '0',
    NonlinearField.secondStart: '1',
    NonlinearField.tolerance: '1e-5',
    NonlinearField.maxSteps: '20',
  };

  NonlinearState build() => NonlinearState(
    texts: {...texts},
    method: RootMethod.brent,
    invalidFields: {NonlinearField.function},
    solution: solution,
  );

  group('NonlinearState', () {
    test('supports value equality', () {
      expect(NonlinearState(), equals(NonlinearState()));
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        texts,
        RootMethod.brent,
        {NonlinearField.function},
        solution,
      ]);
    });

    test('copyWith without arguments returns an equal copy', () {
      expect(build().copyWith(), equals(build()));
    });

    test('copyWith replaces every field', () {
      expect(
        NonlinearState().copyWith(
          texts: texts,
          method: RootMethod.brent,
          invalidFields: {NonlinearField.function},
          solution: () => solution,
        ),
        build(),
      );
    });

    test('copyWith can remove the solution', () {
      expect(build().copyWith(solution: () => null).solution, isNull);
    });

    test('has an input without the solution', () {
      expect(
        build().input,
        NonlinearState(
          texts: texts,
          method: RootMethod.brent,
          invalidFields: {NonlinearField.function},
        ),
      );
    });

    test('only has a precision at the beginning', () {
      final state = NonlinearState();

      expect(state.textOf(NonlinearField.function), '');
      expect(state.textOf(NonlinearField.tolerance), '1e-10');
      expect(state.textOf(NonlinearField.maxSteps), '50');
    });

    test('converts the input to parameters and back', () {
      final parameters = build().toParameters();

      // Changing them would break saved calculations and links.
      expect(parameters, {
        'method': 'brent',
        'f': 'x',
        'a': '0',
        'b': '1',
        'tol': '1e-5',
        'n': '20',
      });
      expect(
        NonlinearState.tryFromParameters(parameters),
        build().copyWith(invalidFields: {}, solution: () => null),
      );
    });

    test('has a second starting point only when the method needs it', () {
      final parameters = build()
          .copyWith(method: RootMethod.newton)
          .toParameters();

      expect(parameters['a'], '0');
      expect(parameters, isNot(contains('b')));
    });

    test('has no state for parameters without a function', () {
      expect(NonlinearState.tryFromParameters({}), isNull);
      expect(NonlinearState.tryFromParameters({'a': '0'}), isNull);
    });

    test('uses the default value of missing or unknown parameters', () {
      final state = NonlinearState.tryFromParameters({
        'f': 'x',
        'method': 'unknown',
      })!;

      expect(state.method, RootMethod.newton);
      expect(state.textOf(NonlinearField.function), 'x');
      expect(state.textOf(NonlinearField.firstStart), '');
      expect(state.textOf(NonlinearField.tolerance), '1e-10');
      expect(state.textOf(NonlinearField.maxSteps), '50');
    });
  });
}
