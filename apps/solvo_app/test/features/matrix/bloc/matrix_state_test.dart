// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/matrix/matrix.dart';

import '../../../utils/matrices.dart';

void main() {
  const position = (row: 1, column: 0);
  final analysis = analyzeMatrix();

  MatrixState build() => MatrixState(
    size: 3,
    cells: {position: '2'},
    invalidCells: {position},
    selectedCell: position,
    decomposition: Decomposition.svd,
    analysis: analysis,
  );

  group('MatrixState', () {
    test('supports value equality', () {
      expect(MatrixState(), equals(MatrixState()));
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        3,
        {position: '2'},
        {position},
        position,
        Decomposition.svd,
        analysis,
      ]);
    });

    test('copyWith without arguments returns an equal copy', () {
      expect(build().copyWith(), equals(build()));
    });

    test('copyWith replaces every field', () {
      expect(
        MatrixState().copyWith(
          size: 3,
          cells: {position: '2'},
          invalidCells: {position},
          selectedCell: () => position,
          decomposition: Decomposition.svd,
          analysis: () => analysis,
        ),
        build(),
      );
    });

    test('copyWith can remove the selected cell and the analysis', () {
      final state = build().copyWith(
        selectedCell: () => null,
        analysis: () => null,
      );

      expect(state.selectedCell, isNull);
      expect(state.analysis, isNull);
    });
  });
}
