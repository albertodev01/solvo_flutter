// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  IterationStep build() => IterationStep(values: [1 / 3, 2], change: 0.0123);

  group('IterationStep', () {
    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        [1 / 3, 2],
        0.0123,
      ]);
    });

    test('formats the values', () {
      expect(build().formatValues(), ['0.333333', '2']);
      expect(build().formatValues(digits: 3), ['0.333', '2']);
    });

    test('formats the change, which is missing before the first step', () {
      expect(build().changeText, '0.012');
      expect(IterationStep(values: [0, 0]).changeText, '—');
    });
  });
}
