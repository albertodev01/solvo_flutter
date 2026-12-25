import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:solvo_app/features/integral/integral.dart';

import '../../../utils/integrals.dart';

class _MockIntegralSolver extends Mock implements IntegralSolver;

void main() {
  final solution = solveIntegral();
  const typed = IntegralState(
    functionText: 'x * sin(x)',
    lowerText: '0',
    upperText: 'pi',
  );

  late IntegralSolver solver;

  setUp(() {
    solver = _MockIntegralSolver();
  });

  group('IntegralBloc', () {
    test('starts empty', () {
      expect(IntegralBloc().state, const IntegralState());
    });

    blocTest<IntegralBloc, IntegralState>(
      'keeps what the user types',
      build: IntegralBloc.new,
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
      build: IntegralBloc.new,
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
      'solves a valid integral',
      setUp: () {
        when(
          () => solver.solve(solution.integral, intervals: 32),
        ).thenReturn(solution);
      },
      build: () => IntegralBloc(solver: solver),
      seed: () => typed,
      act: (bloc) => bloc.add(const IntegralSubmitted()),
      expect: () => [typed.copyWith(solution: () => solution)],
      verify: (_) {
        verify(
          () => solver.solve(solution.integral, intervals: 32),
        ).called(1);
        verifyNoMoreInteractions(solver);
      },
    );

    blocTest<IntegralBloc, IntegralState>(
      'marks the fields that are not valid instead of solving',
      build: () => IntegralBloc(solver: solver),
      act: (bloc) => bloc.add(const IntegralSubmitted()),
      expect: () => [
        IntegralState(invalidFields: IntegralField.values.toSet()),
      ],
      verify: (_) => verifyZeroInteractions(solver),
    );

    blocTest<IntegralBloc, IntegralState>(
      'keeps the solution when the rule changes',
      build: () => IntegralBloc(solver: solver),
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
      build: () => IntegralBloc(solver: solver),
      seed: () => typed.copyWith(solution: () => solution),
      act: (bloc) => bloc.add(const IntegralIntervalsChanged(intervals: 8)),
      expect: () => [typed.copyWith(intervals: 8)],
      verify: (_) => verifyZeroInteractions(solver),
    );
  });
}
