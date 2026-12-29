import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/nonlinear.dart';

class _MockNonlinearSolver extends Mock implements NonlinearSolver;

class _MockHistoryRepository extends Mock implements HistoryRepository;

void main() {
  final solution = solveEquation();
  const typed = NonlinearState(
    texts: {
      NonlinearField.function: 'cos(x) - x',
      NonlinearField.firstStart: '2',
      NonlinearField.tolerance: '1e-10',
      NonlinearField.maxSteps: '50',
    },
  );

  const entry = HistoryEntry(
    tool: 'nonlinear',
    input: 'cos(x) - x = 0, x₀ = 2',
    result: 'x ≈ 0.7390851332',
    parameters: {
      'method': 'newton',
      'f': 'cos(x) - x',
      'a': '2',
      'tol': '1e-10',
      'n': '50',
    },
  );

  late NonlinearSolver solver;
  late HistoryRepository historyRepository;

  setUpAll(() => registerFallbackValue(entry));

  setUp(() {
    solver = _MockNonlinearSolver();
    historyRepository = _MockHistoryRepository();
    when(() => historyRepository.add(any())).thenAnswer((_) async {});
  });

  NonlinearBloc createBloc() {
    return NonlinearBloc(historyRepository: historyRepository, solver: solver);
  }

  group('NonlinearBloc', () {
    test('starts empty', () {
      final bloc = NonlinearBloc(historyRepository: historyRepository);
      addTearDown(bloc.close);

      expect(bloc.state, const NonlinearState());
    });

    blocTest<NonlinearBloc, NonlinearState>(
      'keeps what the user types',
      build: createBloc,
      act: (bloc) => bloc
        ..add(
          const NonlinearFieldEdited(
            field: NonlinearField.function,
            text: 'cos(x) - x',
          ),
        )
        ..add(
          const NonlinearFieldEdited(
            field: NonlinearField.firstStart,
            text: '2',
          ),
        ),
      skip: 1,
      expect: () => [typed],
    );

    blocTest<NonlinearBloc, NonlinearState>(
      'removes the solution and the error of an edited field',
      build: createBloc,
      seed: () => typed.copyWith(
        invalidFields: {NonlinearField.function, NonlinearField.tolerance},
        solution: () => solution,
      ),
      act: (bloc) => bloc.add(
        const NonlinearFieldEdited(field: NonlinearField.function, text: 'x'),
      ),
      expect: () => [
        typed.copyWith(
          texts: {...typed.texts, NonlinearField.function: 'x'},
          invalidFields: {NonlinearField.tolerance},
          solution: () => null,
        ),
      ],
    );

    blocTest<NonlinearBloc, NonlinearState>(
      'removes the solution and the errors of the starting points when the '
      'method changes',
      build: createBloc,
      seed: () => typed.copyWith(
        invalidFields: {NonlinearField.function, NonlinearField.firstStart},
        solution: () => solution,
      ),
      act: (bloc) => bloc.add(
        const NonlinearMethodSelected(method: RootMethod.brent),
      ),
      expect: () => [
        typed.copyWith(
          method: RootMethod.brent,
          invalidFields: {NonlinearField.function},
        ),
      ],
      verify: (_) => verifyZeroInteractions(solver),
    );

    blocTest<NonlinearBloc, NonlinearState>(
      'keeps the solution when the same method is selected again',
      build: createBloc,
      seed: () => typed.copyWith(solution: () => solution),
      act: (bloc) => bloc.add(
        const NonlinearMethodSelected(method: RootMethod.newton),
      ),
      expect: () => <NonlinearState>[],
    );

    blocTest<NonlinearBloc, NonlinearState>(
      'solves a valid equation and saves it in the history',
      setUp: () {
        when(() => solver.solve(solution.equation)).thenReturn(solution);
      },
      build: createBloc,
      seed: () => typed,
      act: (bloc) => bloc.add(const NonlinearSubmitted()),
      expect: () => [typed.copyWith(solution: () => solution)],
      verify: (_) {
        verify(() => solver.solve(solution.equation)).called(1);
        verifyNoMoreInteractions(solver);
        verify(() => historyRepository.add(entry)).called(1);
      },
    );

    blocTest<NonlinearBloc, NonlinearState>(
      'solves the initial equation immediately',
      setUp: () {
        when(() => solver.solve(solution.equation)).thenReturn(solution);
      },
      build: () => NonlinearBloc(
        historyRepository: historyRepository,
        solver: solver,
        initialState: typed,
      ),
      // The solution is in the first state, which isn't emitted.
      expect: () => <NonlinearState>[],
      verify: (bloc) {
        expect(bloc.state, typed.copyWith(solution: () => solution));
        verify(() => solver.solve(solution.equation)).called(1);
        verify(() => historyRepository.add(entry)).called(1);
      },
    );

    final failed = NonlinearSolution(
      equation: solution.equation,
      startPoints: solution.startPoints,
      failure: RootFailure.outOfSteps,
    );

    blocTest<NonlinearBloc, NonlinearState>(
      'saves nothing when there is no root',
      setUp: () {
        when(() => solver.solve(solution.equation)).thenReturn(failed);
      },
      build: createBloc,
      seed: () => typed,
      act: (bloc) => bloc.add(const NonlinearSubmitted()),
      expect: () => [typed.copyWith(solution: () => failed)],
      verify: (_) {
        verify(() => solver.solve(solution.equation)).called(1);
        verifyZeroInteractions(historyRepository);
      },
    );

    for (final (method, startFields) in [
      (RootMethod.newton, {NonlinearField.firstStart}),
      (
        RootMethod.bisection,
        {NonlinearField.firstStart, NonlinearField.secondStart},
      ),
    ]) {
      final empty = NonlinearState(texts: const {}, method: method);

      blocTest<NonlinearBloc, NonlinearState>(
        'marks the fields of ${method.name} that are not valid instead of '
        'solving',
        build: createBloc,
        seed: () => empty,
        act: (bloc) => bloc.add(const NonlinearSubmitted()),
        expect: () => [
          empty.copyWith(
            invalidFields: {
              NonlinearField.function,
              ...startFields,
              NonlinearField.tolerance,
              NonlinearField.maxSteps,
            },
          ),
        ],
        verify: (_) {
          verifyZeroInteractions(solver);
          verifyZeroInteractions(historyRepository);
        },
      );
    }
  });
}
