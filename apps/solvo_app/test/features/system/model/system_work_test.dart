// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

void main() {
  const factor = MatrixFactor(
    name: 'L',
    rows: [
      ['1'],
    ],
  );
  const step = IterationStep(values: [1]);

  group('DirectWork', () {
    DirectWork build() => DirectWork(
      factors: [factor],
      lines: ['x₁ = 1'],
      formula: 'A = L · U',
      rowOrder: '2, 1',
    );

    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        [factor],
        ['x₁ = 1'],
        'A = L · U',
        '2, 1',
      ]);
    });
  });

  group('IterativeWork', () {
    IterativeWork build() {
      return IterativeWork(steps: [step, step, step], isDominant: true);
    }

    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        [step, step, step],
        true,
      ]);
    });

    test('does not count the starting values', () {
      expect(build().stepCount, 2);
    });
  });
}
