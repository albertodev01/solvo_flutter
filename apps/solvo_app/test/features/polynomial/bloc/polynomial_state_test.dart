// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/polynomials.dart';

void main() {
  final solution = solvePolynomial();

  PolynomialState build() => PolynomialState(
    degree: 3,
    isAnyDegree: true,
    texts: {3: '1', 2: '-2', 0: '3+2i'},
    invalidPowers: {1},
    hasFailed: true,
    solution: solution,
  );

  group('PolynomialState', () {
    test('supports value equality', () {
      expect(PolynomialState(), equals(PolynomialState()));
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        3,
        true,
        {3: '1', 2: '-2', 0: '3+2i'},
        {1},
        true,
        solution,
      ]);
    });

    test('copyWith without arguments returns an equal copy', () {
      expect(build().copyWith(), equals(build()));
    });

    test('copyWith replaces every field', () {
      expect(
        PolynomialState().copyWith(
          degree: 3,
          isAnyDegree: true,
          texts: {3: '1', 2: '-2', 0: '3+2i'},
          invalidPowers: {1},
          hasFailed: true,
          solution: () => solution,
        ),
        build(),
      );
    });

    test('copyWith can remove the solution', () {
      expect(build().copyWith(solution: () => null).solution, isNull);
    });

    test('has an input without the results', () {
      expect(
        build().input,
        PolynomialState(
          degree: 3,
          isAnyDegree: true,
          texts: {3: '1', 2: '-2', 0: '3+2i'},
          invalidPowers: {1},
        ),
      );
    });

    test('starts from an empty quadratic equation', () {
      final state = PolynomialState();

      expect(state.powers, [2, 1, 0]);
      expect(state.textOf(2), '');
      expect(state.equation, 'ax² + bx + c = 0');
    });

    test('reads the coefficients from the highest degree', () {
      expect(build().coefficients, [
        Complex(1, 0),
        Complex(-2, 0),
        Complex.zero(),
        Complex(3, 2),
      ]);
      expect(build().equation, 'x³ - 2x² + (3 + 2i) = 0');
    });

    test('has no value for a coefficient that is not a number', () {
      final state = PolynomialState(texts: {2: '1', 1: 'a', 0: ' '});

      expect(state.coefficients, [Complex(1, 0), null, Complex.zero()]);
      expect(state.equation, 'x² + ?x = 0');
    });

    test('ignores the coefficients above the degree', () {
      final state = build().copyWith(degree: 2);

      expect(state.equation, '-2x² + (3 + 2i) = 0');
      expect(state.toParameters(), {'c': '-2;;3+2i'});
    });

    test('converts the input to parameters and back', () {
      final parameters = build().toParameters();

      // Changing them would break saved calculations and links.
      expect(parameters, {'c': '1;-2;;3+2i'});
      expect(
        PolynomialState.tryFromParameters(parameters),
        PolynomialState(degree: 3, texts: {3: '1', 2: '-2', 0: '3+2i'}),
      );
    });

    test('changes the degree one at a time above the fourth', () {
      bool isAnyDegree(int degree) {
        final parameters = {'c': List.filled(degree + 1, '1').join(';')};
        return PolynomialState.tryFromParameters(parameters)!.isAnyDegree;
      }

      expect([1, 4, 5, 8].map(isAnyDegree), [false, false, true, true]);
    });

    test('has no state for parameters without a valid degree', () {
      expect(PolynomialState.tryFromParameters({}), isNull);
      expect(PolynomialState.tryFromParameters({'c': ''}), isNull);
      expect(PolynomialState.tryFromParameters({'c': '1'}), isNull);
      expect(PolynomialState.tryFromParameters({'c': ';' * 9}), isNull);
    });
  });
}
