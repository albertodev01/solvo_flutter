import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/matrix/matrix.dart';

import '../../../utils/matrices.dart';

void main() {
  const first = (row: 0, column: 0);
  const last = (row: 1, column: 1);
  final analysis = analyzeMatrix();

  group('MatrixBloc', () {
    test('starts from an empty matrix', () {
      expect(MatrixBloc().state, const MatrixState());
    });

    blocTest<MatrixBloc, MatrixState>(
      'keeps the cells but not the results when the size changes',
      build: MatrixBloc.new,
      seed: () => MatrixState(
        size: 3,
        cells: const {first: '1', (row: 2, column: 2): '9'},
        invalidCells: const {first},
        selectedCell: first,
        analysis: analysis,
      ),
      act: (bloc) => bloc.add(const MatrixSizeChanged(size: 2)),
      expect: () => const [
        MatrixState(cells: {first: '1', (row: 2, column: 2): '9'}),
      ],
    );

    blocTest<MatrixBloc, MatrixState>(
      'removes the results and the error of the edited cell',
      build: MatrixBloc.new,
      seed: () => MatrixState(
        cells: const {first: 'x', last: 'y'},
        invalidCells: const {first, last},
        analysis: analysis,
      ),
      act: (bloc) {
        bloc.add(const MatrixCellEdited(position: first, text: '2'));
      },
      expect: () => const [
        MatrixState(cells: {first: '2', last: 'y'}, invalidCells: {last}),
      ],
    );

    blocTest<MatrixBloc, MatrixState>(
      'selects a cell and then none',
      build: MatrixBloc.new,
      act: (bloc) => bloc
        ..add(const MatrixCellSelected(position: last))
        ..add(const MatrixCellSelected(position: null)),
      expect: () => const [
        MatrixState(selectedCell: last),
        MatrixState(),
      ],
    );

    blocTest<MatrixBloc, MatrixState>(
      'keeps the results when the decomposition changes',
      build: MatrixBloc.new,
      seed: () => MatrixState(analysis: analysis),
      act: (bloc) => bloc.add(
        const MatrixDecompositionSelected(decomposition: Decomposition.qr),
      ),
      expect: () => [
        MatrixState(decomposition: Decomposition.qr, analysis: analysis),
      ],
    );

    blocTest<MatrixBloc, MatrixState>(
      'analyzes the matrix only when asked to, and closes the entry bar',
      build: MatrixBloc.new,
      seed: () => const MatrixState(
        cells: {
          first: '4',
          (row: 0, column: 1): '1',
          (row: 1, column: 0): '1',
          // Hidden cells don't matter, even when they aren't valid.
          (row: 4, column: 4): 'x',
        },
        selectedCell: last,
      ),
      act: (bloc) => bloc
        ..add(const MatrixCellEdited(position: last, text: '3'))
        ..add(const MatrixSubmitted()),
      verify: (bloc) {
        expect(bloc.state.analysis, analysis);
        expect(bloc.state.selectedCell, isNull);
      },
      skip: 1,
      expect: () => [isA<MatrixState>()],
    );

    blocTest<MatrixBloc, MatrixState>(
      'reads empty cells as zero',
      build: MatrixBloc.new,
      seed: () => const MatrixState(cells: {first: ' '}),
      act: (bloc) => bloc.add(const MatrixSubmitted()),
      verify: (bloc) {
        expect(bloc.state.invalidCells, isEmpty);
        expect(bloc.state.analysis?.rank, '0');
      },
    );

    blocTest<MatrixBloc, MatrixState>(
      'marks the cells that are not valid or too large',
      build: MatrixBloc.new,
      seed: () => MatrixState(
        cells: const {first: '3+', (row: 0, column: 1): '1', last: '1e51'},
        analysis: analysis,
      ),
      act: (bloc) => bloc.add(const MatrixSubmitted()),
      expect: () => const [
        MatrixState(
          cells: {first: '3+', (row: 0, column: 1): '1', last: '1e51'},
          invalidCells: {first, last},
        ),
      ],
    );
  });
}
