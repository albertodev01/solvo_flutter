// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/integral/integral.dart';

void main() {
  DefiniteIntegral build() => DefiniteIntegral(
    evaluator: ExpressionEvaluator('x * sin(x)'),
    lower: 0,
    upper: math.pi,
    functionLabel: 'x·sin(x)',
    lowerLabel: '0',
    upperLabel: 'π',
  );

  group('DefiniteIntegral', () {
    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        ExpressionEvaluator('x * sin(x)'),
        0.0,
        math.pi,
        'x·sin(x)',
        '0',
        'π',
      ]);
    });

    test('tryParse reads the texts of the user', () {
      expect(
        DefiniteIntegral.tryParse(
          functionText: 'x * sin(x)',
          lowerText: ' 0 ',
          upperText: 'pi',
        ),
        build(),
      );
    });

    test('tryParse returns null when any text is not valid', () {
      for (final (function, lower, upper) in [
        ('foo(', '0', '1'),
        ('x', '', '1'),
        ('x', '0', 'x'),
      ]) {
        expect(
          DefiniteIntegral.tryParse(
            functionText: function,
            lowerText: lower,
            upperText: upper,
          ),
          isNull,
        );
      }
    });
  });
}
