// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/integral/integral.dart';

import '../../../utils/integrals.dart';

void main() {
  final solution = solveIntegral();

  IntegralState build() => IntegralState(
    functionText: 'x',
    lowerText: '0',
    upperText: '1',
    invalidFields: {IntegralField.function},
    rule: IntegrationRule.adaptive,
    intervals: 8,
    solution: solution,
  );

  group('IntegralState', () {
    test('supports value equality', () {
      expect(IntegralState(), equals(IntegralState()));
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        'x',
        '0',
        '1',
        {IntegralField.function},
        IntegrationRule.adaptive,
        8,
        solution,
      ]);
    });

    test('copyWith without arguments returns an equal copy', () {
      expect(build().copyWith(), equals(build()));
    });

    test('copyWith replaces every field', () {
      expect(
        IntegralState().copyWith(
          functionText: 'x',
          lowerText: '0',
          upperText: '1',
          invalidFields: {IntegralField.function},
          rule: IntegrationRule.adaptive,
          intervals: 8,
          solution: () => solution,
        ),
        build(),
      );
    });

    test('copyWith can remove the solution', () {
      expect(build().copyWith(solution: () => null).solution, isNull);
    });
  });
}
