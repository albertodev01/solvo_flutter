// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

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

    test('has the positions of the cells row by row', () {
      expect(MatrixState().positions, [
        (row: 0, column: 0),
        (row: 0, column: 1),
        (row: 1, column: 0),
        (row: 1, column: 1),
      ]);
      expect(MatrixState(size: 5).positions, hasLength(25));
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

    test('has an input without the results', () {
      expect(
        build().input,
        MatrixState(
          size: 3,
          cells: {position: '2'},
          invalidCells: {position},
          selectedCell: position,
        ),
      );
    });

    test('converts the visible cells to parameters and back', () {
      const cells = {(row: 0, column: 1): '2,5', (row: 1, column: 0): '1/2'};
      final state = MatrixState(
        cells: {...cells, (row: 4, column: 4): '9'},
        analysis: analysis,
      );

      // Changing them would break saved calculations and links.
      expect(state.toParameters(), {'size': '2', 'cells': ';2,5;1/2;'});
      expect(
        MatrixState.tryFromParameters(state.toParameters()),
        MatrixState(cells: cells),
      );
    });

    test('has no state for parameters without a valid size and cells', () {
      expect(MatrixState.tryFromParameters({}), isNull);
      expect(MatrixState.tryFromParameters({'size': '2'}), isNull);
      expect(MatrixState.tryFromParameters({'cells': '1;2;3;4'}), isNull);

      for (final size in ['x', '1', '6', '-2']) {
        expect(
          MatrixState.tryFromParameters({'size': size, 'cells': '1'}),
          isNull,
        );
      }
    });

    test('ignores missing cells and those outside the matrix', () {
      expect(
        MatrixState.tryFromParameters({'size': '2', 'cells': '1'}),
        MatrixState(cells: {(row: 0, column: 0): '1'}),
      );
      expect(
        MatrixState.tryFromParameters({'size': '2', 'cells': ';;;4;5;6'}),
        MatrixState(cells: {(row: 1, column: 1): '4'}),
      );
    });
  });
}
