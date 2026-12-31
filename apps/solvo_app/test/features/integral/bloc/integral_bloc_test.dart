import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/integrals.dart';

class _MockIntegralSolver extends Mock implements IntegralSolver;

class _MockHistoryRepository extends Mock implements HistoryRepository;

void main() {
  final solution = solveIntegral();
  const typed = IntegralState(
    functionText: 'x * sin(x)',
    lowerText: '0',
    upperText: 'pi',
  );

  const entry = HistoryEntry(
    tool: 'integral',
    input: '∫ x·sin(x) dx, [0, π]',
    result: '≈ 3.1415942768',
    parameters: {
      'f': 'x * sin(x)',
      'a': '0',
      'b': 'pi',
      'rule': 'simpson',
      'n': '32',
    },
  );

  late IntegralSolver solver;
  late HistoryRepository historyRepository;

  setUpAll(() => registerFallbackValue(entry));

  setUp(() {
    solver = _MockIntegralSolver();
    historyRepository = _MockHistoryRepository();
    when(() => historyRepository.add(any())).thenAnswer((_) async {});
  });

  IntegralBloc createBloc() {
    return IntegralBloc(historyRepository: historyRepository, solver: solver);
  }

  group('IntegralBloc', () {
    test('starts empty', () {
      final bloc = IntegralBloc(historyRepository: historyRepository);
      addTearDown(bloc.close);

      expect(bloc.state, const IntegralState());
    });

    blocTest<IntegralBloc, IntegralState>(
      'keeps what the user types',
      build: createBloc,
      act: (bloc) => bloc
        ..add(
          const IntegralFieldEdited(
            field: IntegralField.function,
            text: 'x * sin(x)',
          ),
        )
        ..add(
          const IntegralFieldEdited(
            field: IntegralField.lowerBound,
            text: '0',
          ),
        )
        ..add(
          const IntegralFieldEdited(
            field: IntegralField.upperBound,
            text: 'pi',
          ),
        ),
      skip: 2,
      expect: () => [typed],
    );

    blocTest<IntegralBloc, IntegralState>(
      'removes the solution and the error of an edited field',
      build: createBloc,
      seed: () => typed.copyWith(
        invalidFields: {IntegralField.function, IntegralField.lowerBound},
        solution: () => solution,
      ),
      act: (bloc) => bloc.add(
        const IntegralFieldEdited(field: IntegralField.function, text: 'x'),
      ),
      expect: () => [
        typed.copyWith(
          functionText: 'x',
          invalidFields: {IntegralField.lowerBound},
        ),
      ],
    );

    blocTest<IntegralBloc, IntegralState>(
      'solves a valid integral and saves it in the history',
      setUp: () {
        when(
          () => solver.solve(solution.integral, intervals: 32),
        ).thenReturn(solution);
      },
      build: createBloc,
      seed: () => typed,
      act: (bloc) => bloc.add(const IntegralSubmitted()),
      expect: () => [typed.copyWith(solution: () => solution)],
      verify: (_) {
        verify(
          () => solver.solve(solution.integral, intervals: 32),
        ).called(1);
        verifyNoMoreInteractions(solver);
        verify(() => historyRepository.add(entry)).called(1);
      },
    );

    blocTest<IntegralBloc, IntegralState>(
      'solves the initial integral immediately',
      setUp: () {
        when(
          () => solver.solve(solution.integral, intervals: 32),
        ).thenReturn(solution);
      },
      build: () => IntegralBloc(
        historyRepository: historyRepository,
        solver: solver,
        initialState: typed,
      ),
      // The solution is in the first state, which isn't emitted.
      expect: () => <IntegralState>[],
      verify: (bloc) {
        expect(bloc.state, typed.copyWith(solution: () => solution));
        verify(
          () => solver.solve(solution.integral, intervals: 32),
        ).called(1);
        verify(() => historyRepository.add(entry)).called(1);
      },
    );

    for (final (description, reliableRules) in const [
      ('when no result can be trusted', <IntegrationRule>{}),
      (
        'when the result of the selected rule may be wrong',
        {IntegrationRule.adaptive},
      ),
    ]) {
      final unreliable = IntegralSolution(
        integral: solution.integral,
        intervals: solution.intervals,
        values: solution.values,
        reliableRules: reliableRules,
        noise: solution.noise,
        bounds: solution.bounds,
      );

      blocTest<IntegralBloc, IntegralState>(
        'saves nothing $description',
        setUp: () {
          when(
            () => solver.solve(solution.integral, intervals: 32),
          ).thenReturn(unreliable);
        },
        build: createBloc,
        seed: () => typed,
        act: (bloc) => bloc.add(const IntegralSubmitted()),
        expect: () => [typed.copyWith(solution: () => unreliable)],
        verify: (_) {
          verify(
            () => solver.solve(solution.integral, intervals: 32),
          ).called(1);
          verifyZeroInteractions(historyRepository);
        },
      );
    }

    blocTest<IntegralBloc, IntegralState>(
      'marks the fields that are not valid instead of solving',
      build: createBloc,
      act: (bloc) => bloc.add(const IntegralSubmitted()),
      expect: () => [
        IntegralState(invalidFields: IntegralField.values.toSet()),
      ],
      verify: (_) {
        verifyZeroInteractions(solver);
        verifyZeroInteractions(historyRepository);
      },
    );

    blocTest<IntegralBloc, IntegralState>(
      'keeps the solution when the rule changes',
      build: createBloc,
      seed: () => typed.copyWith(solution: () => solution),
      act: (bloc) => bloc.add(
        const IntegralRuleSelected(rule: IntegrationRule.adaptive),
      ),
      expect: () => [
        typed.copyWith(
          rule: IntegrationRule.adaptive,
          solution: () => solution,
        ),
      ],
      verify: (_) => verifyZeroInteractions(solver),
    );

    blocTest<IntegralBloc, IntegralState>(
      'removes the solution when the number of intervals changes',
      build: createBloc,
      seed: () => typed.copyWith(solution: () => solution),
      act: (bloc) => bloc.add(const IntegralIntervalsChanged(intervals: 8)),
      expect: () => [typed.copyWith(intervals: 8)],
      verify: (_) => verifyZeroInteractions(solver),
    );
  });
}
