import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/systems.dart';

class _MockHistoryRepository extends Mock implements HistoryRepository;

void main() {
  const first = (row: 0, column: 0);
  const lastKnown = (row: 1, column: SystemState.knownColumn);
  const cells = {
    first: '4',
    (row: 0, column: 1): '1',
    (row: 0, column: SystemState.knownColumn): '5',
    (row: 1, column: 0): '1',
    (row: 1, column: 1): '3',
    lastKnown: '4',
  };
  final solution = solveSystem();

  late HistoryRepository historyRepository;

  setUpAll(() {
    registerFallbackValue(
      const HistoryEntry(tool: 'system', input: '', result: ''),
    );
  });

  setUp(() {
    historyRepository = _MockHistoryRepository();
    when(() => historyRepository.add(any())).thenAnswer((_) async {});
  });

  SystemBloc createBloc() => SystemBloc(historyRepository: historyRepository);

  group('SystemBloc', () {
    test('starts from an empty system', () {
      final bloc = createBloc();
      addTearDown(bloc.close);

      expect(bloc.state, const SystemState());
    });

    blocTest<SystemBloc, SystemState>(
      'keeps the cells but not the results when the size changes',
      build: createBloc,
      seed: () => SystemState(
        size: 3,
        cells: cells,
        invalidCells: const {first},
        invalidStarts: const {2},
        selectedCell: first,
        result: solution,
      ),
      act: (bloc) => bloc.add(const SystemSizeChanged(size: 2)),
      expect: () => const [SystemState(cells: cells)],
    );

    blocTest<SystemBloc, SystemState>(
      'removes the results and the error of the edited cell',
      build: createBloc,
      seed: () => SystemState(
        cells: const {first: 'x', lastKnown: 'y'},
        invalidCells: const {first, lastKnown},
        result: solution,
      ),
      act: (bloc) {
        bloc.add(const SystemCellEdited(position: first, text: '2'));
      },
      expect: () => const [
        SystemState(
          cells: {first: '2', lastKnown: 'y'},
          invalidCells: {lastKnown},
        ),
      ],
    );

    blocTest<SystemBloc, SystemState>(
      'selects a cell and then none',
      build: createBloc,
      act: (bloc) => bloc
        ..add(const SystemCellSelected(position: lastKnown))
        ..add(const SystemCellSelected(position: null)),
      expect: () => const [
        SystemState(selectedCell: lastKnown),
        SystemState(),
      ],
    );

    blocTest<SystemBloc, SystemState>(
      'removes the results only when the method is another one',
      build: createBloc,
      seed: () => SystemState(result: solution),
      act: (bloc) => bloc
        ..add(const SystemMethodSelected(method: SystemMethod.gauss))
        ..add(const SystemMethodSelected(method: SystemMethod.lu)),
      expect: () => const [SystemState(method: SystemMethod.lu)],
    );

    blocTest<SystemBloc, SystemState>(
      'removes the results and the error of the edited setting',
      build: createBloc,
      seed: () => SystemState(
        texts: const {SystemField.tolerance: 'x'},
        starts: const {1: 'y'},
        invalidFields: const {SystemField.tolerance, SystemField.maxSteps},
        invalidStarts: const {0, 1},
        result: solution,
      ),
      act: (bloc) => bloc
        ..add(const SystemFieldEdited(field: SystemField.tolerance, text: '1'))
        ..add(const SystemStartEdited(index: 1, text: '2')),
      expect: () => const [
        SystemState(
          texts: {SystemField.tolerance: '1'},
          starts: {1: 'y'},
          invalidFields: {SystemField.maxSteps},
          invalidStarts: {0, 1},
        ),
        SystemState(
          texts: {SystemField.tolerance: '1'},
          starts: {1: '2'},
          invalidFields: {SystemField.maxSteps},
          invalidStarts: {0},
        ),
      ],
    );

    blocTest<SystemBloc, SystemState>(
      'solves the system, closes the entry bar and saves it',
      build: createBloc,
      seed: () => const SystemState(
        cells: {
          ...cells,
          // Hidden cells don't matter, even when they aren't valid.
          (row: 4, column: 4): 'x',
        },
        selectedCell: first,
      ),
      act: (bloc) => bloc.add(const SystemSubmitted()),
      expect: () => [
        SystemState(
          cells: const {...cells, (row: 4, column: 4): 'x'},
          result: solution,
        ),
      ],
      verify: (_) => verify(
        () => historyRepository.add(
          const HistoryEntry(
            tool: 'system',
            input: '[4, 1 | 5; 1, 3 | 4]',
            result: 'x = (1, 1)',
            parameters: {
              'size': '2',
              'cells': '4;1;5;1;3;4',
              'method': 'gauss',
            },
          ),
        ),
      ).called(1),
    );

    blocTest<SystemBloc, SystemState>(
      'uses the settings of the iterative methods',
      build: createBloc,
      seed: () => const SystemState(
        cells: cells,
        method: SystemMethod.sor,
        texts: {
          SystemField.relaxation: '1.2',
          SystemField.tolerance: '1e-6',
          SystemField.maxSteps: '30',
        },
        starts: {1: '1/2'},
      ),
      act: (bloc) => bloc.add(const SystemSubmitted()),
      verify: (bloc) {
        expect(
          bloc.state.result,
          solveSystem(
            method: SystemMethod.sor,
            settings: const IterationSettings(
              starts: [0, 0.5],
              relaxation: 1.2,
              tolerance: 1e-6,
              maxSteps: 30,
            ),
          ),
        );
        verify(() => historyRepository.add(any())).called(1);
      },
    );

    blocTest<SystemBloc, SystemState>(
      'solves the initial system immediately',
      build: () => SystemBloc(
        historyRepository: historyRepository,
        initialState: const SystemState(cells: cells),
      ),
      // The solution is in the first state, which isn't emitted.
      expect: () => <SystemState>[],
      verify: (bloc) {
        expect(bloc.state.result, solution);
        verify(() => historyRepository.add(any())).called(1);
      },
    );

    blocTest<SystemBloc, SystemState>(
      'does not save a system without a solution',
      build: createBloc,
      act: (bloc) => bloc.add(const SystemSubmitted()),
      expect: () => const [
        SystemState(
          result: SystemFailure(
            method: SystemMethod.gauss,
            reason: SystemFailureReason.manySolutions,
          ),
        ),
      ],
      verify: (_) => verifyZeroInteractions(historyRepository),
    );

    blocTest<SystemBloc, SystemState>(
      'marks everything that is not valid',
      build: createBloc,
      seed: () => SystemState(
        cells: Map.of(cells)..addAll({first: '3+', lastKnown: '1e51'}),
        method: SystemMethod.sor,
        texts: const {
          SystemField.relaxation: '2',
          SystemField.tolerance: '0',
          SystemField.maxSteps: '1.5',
        },
        starts: const {0: 'i', 1: '3'},
      ),
      act: (bloc) => bloc.add(const SystemSubmitted()),
      verify: (bloc) {
        final state = bloc.state;
        expect(state.result, isNull);
        expect(state.invalidCells, {first, lastKnown});
        expect(state.invalidFields, SystemField.values.toSet());
        expect(state.invalidStarts, {0});
        verifyZeroInteractions(historyRepository);
      },
    );

    blocTest<SystemBloc, SystemState>(
      'needs only the relaxation of SOR',
      build: createBloc,
      seed: () => const SystemState(
        cells: cells,
        method: SystemMethod.jacobi,
        texts: {
          SystemField.relaxation: 'x',
          SystemField.tolerance: '1e-10',
          SystemField.maxSteps: '50',
        },
      ),
      act: (bloc) => bloc.add(const SystemSubmitted()),
      verify: (bloc) {
        expect(bloc.state.invalidFields, isEmpty);
        expect(bloc.state.result, isA<SystemSolution>());
      },
    );

    blocTest<SystemBloc, SystemState>(
      'ignores the settings with a direct method',
      build: createBloc,
      seed: () => const SystemState(
        cells: cells,
        texts: {SystemField.tolerance: 'x'},
        starts: {0: 'x'},
        invalidFields: {SystemField.tolerance},
        invalidStarts: {0},
      ),
      act: (bloc) => bloc.add(const SystemSubmitted()),
      verify: (bloc) {
        expect(bloc.state.invalidFields, isEmpty);
        expect(bloc.state.invalidStarts, isEmpty);
        expect(bloc.state.result, solution);
      },
    );
  });
}
