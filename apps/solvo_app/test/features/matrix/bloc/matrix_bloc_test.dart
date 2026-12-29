import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/matrices.dart';

class _MockHistoryRepository extends Mock implements HistoryRepository;

void main() {
  const first = (row: 0, column: 0);
  const last = (row: 1, column: 1);
  final analysis = analyzeMatrix();

  late HistoryRepository historyRepository;

  setUpAll(() {
    registerFallbackValue(
      const HistoryEntry(tool: 'matrix', input: '', result: ''),
    );
  });

  setUp(() {
    historyRepository = _MockHistoryRepository();
    when(() => historyRepository.add(any())).thenAnswer((_) async {});
  });

  MatrixBloc createBloc() => MatrixBloc(historyRepository: historyRepository);

  group('MatrixBloc', () {
    test('starts from an empty matrix', () {
      final bloc = createBloc();
      addTearDown(bloc.close);

      expect(bloc.state, const MatrixState());
    });

    blocTest<MatrixBloc, MatrixState>(
      'keeps the cells but not the results when the size changes',
      build: createBloc,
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
      build: createBloc,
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
      build: createBloc,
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
      build: createBloc,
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
      build: createBloc,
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
        verify(
          () => historyRepository.add(
            const HistoryEntry(
              tool: 'matrix',
              input: '[4, 1; 1, 3]',
              result: 'det = 11',
              parameters: {'size': '2', 'cells': '4;1;1;3'},
            ),
          ),
        ).called(1);
      },
      skip: 1,
      expect: () => [isA<MatrixState>()],
    );

    blocTest<MatrixBloc, MatrixState>(
      'analyzes the initial matrix immediately',
      build: () => MatrixBloc(
        historyRepository: historyRepository,
        initialState: const MatrixState(
          cells: {
            first: '4',
            (row: 0, column: 1): '1',
            (row: 1, column: 0): '1',
            last: '3',
          },
        ),
      ),
      // The analysis is in the first state, which isn't emitted.
      expect: () => <MatrixState>[],
      verify: (bloc) {
        expect(bloc.state.analysis, analysis);
        verify(() => historyRepository.add(any())).called(1);
      },
    );

    blocTest<MatrixBloc, MatrixState>(
      'reads empty cells as zero',
      build: createBloc,
      seed: () => const MatrixState(cells: {first: ' '}),
      act: (bloc) => bloc.add(const MatrixSubmitted()),
      verify: (bloc) {
        expect(bloc.state.invalidCells, isEmpty);
        expect(bloc.state.analysis?.rank, 0);
      },
    );

    blocTest<MatrixBloc, MatrixState>(
      'saves the values in the history, and also what was typed',
      build: createBloc,
      seed: () => const MatrixState(
        cells: {
          first: '1/2',
          (row: 0, column: 1): '2,5',
          last: ' 3+2i',
        },
      ),
      act: (bloc) => bloc.add(const MatrixSubmitted()),
      verify: (_) => verify(
        () => historyRepository.add(
          const HistoryEntry(
            tool: 'matrix',
            input: '[0.5, 2.5; 0, 3+2i]',
            result: 'det = 1.5 + i',
            parameters: {'size': '2', 'cells': '1/2;2,5;; 3+2i'},
          ),
        ),
      ).called(1),
    );

    blocTest<MatrixBloc, MatrixState>(
      'marks the cells that are not valid or too large',
      build: createBloc,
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
      verify: (_) => verifyZeroInteractions(historyRepository),
    );
  });
}
