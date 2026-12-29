// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  MatrixFactor build() => MatrixFactor(
    name: 'L',
    rows: [
      ['1', '0'],
      ['2', '1'],
    ],
    isAugmented: true,
  );

  group('MatrixFactor', () {
    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        'L',
        [
          ['1', '0'],
          ['2', '1'],
        ],
        true,
      ]);
    });
  });
}
