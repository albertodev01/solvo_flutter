import 'package:bloc_test/bloc_test.dart';
import 'package:equations/equations.dart' show Complex;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

import '../../../utils/polynomials.dart';

class _MockPolynomialSolver extends Mock implements PolynomialSolver;

class _MockHistoryRepository extends Mock implements HistoryRepository;

void main() {
  const typed = PolynomialState(
    degree: 3,
    texts: {3: '1', 2: '-2', 1: '-5', 0: '6'},
  );
  const values = [
    Complex.fromReal(1),
    Complex.fromReal(-2),
    Complex.fromReal(-5),
    Complex.fromReal(6),
  ];
  const entry = HistoryEntry(
    tool: 'polynomial',
    input: 'x³ - 2x² - 5x + 6 = 0',
    result: '-2, 1, 3',
    parameters: {'c': '1;-2;-5;6'},
  );
  final solution = solvePolynomial();
  final solved = typed.copyWith(solution: () => solution);

  late PolynomialSolver solver;
  late HistoryRepository historyRepository;

  setUpAll(() => registerFallbackValue(entry));

  setUp(() {
    solver = _MockPolynomialSolver();
    historyRepository = _MockHistoryRepository();
    when(() => solver.solve(any())).thenReturn(solution);
    when(() => historyRepository.add(any())).thenAnswer((_) async {});
  });

  PolynomialBloc createBloc() {
    return PolynomialBloc(historyRepository: historyRepository, solver: solver);
  }

  group('PolynomialBloc', () {
    test('starts empty', () {
      final bloc = PolynomialBloc(historyRepository: historyRepository);
      addTearDown(bloc.close);

      expect(bloc.state, const PolynomialState());
      verifyZeroInteractions(historyRepository);
    });

    blocTest<PolynomialBloc, PolynomialState>(
      'keeps what the user types',
      build: createBloc,
      act: (bloc) => bloc
        ..add(const PolynomialCoefficientEdited(power: 2, text: '1'))
        ..add(const PolynomialCoefficientEdited(power: 0, text: '-4')),
      expect: () => const [
        PolynomialState(texts: {2: '1'}),
        PolynomialState(texts: {2: '1', 0: '-4'}),
      ],
    );

    blocTest<PolynomialBloc, PolynomialState>(
      'removes the results and the error of an edited coefficient',
      build: createBloc,
      seed: () => solved.copyWith(invalidPowers: {3, 1}, hasFailed: true),
      act: (bloc) => bloc.add(
        const PolynomialCoefficientEdited(power: 1, text: '7'),
      ),
      expect: () => [
        typed.copyWith(
          texts: {...typed.texts, 1: '7'},
          invalidPowers: {3},
        ),
      ],
    );

    blocTest<PolynomialBloc, PolynomialState>(
      'removes the results with another degree, but keeps the coefficients',
      build: createBloc,
      seed: () => solved.copyWith(invalidPowers: {3}, hasFailed: true),
      act: (bloc) => bloc.add(
        const PolynomialDegreeChanged(degree: 2, isAnyDegree: false),
      ),
      expect: () => [typed.copyWith(degree: 2)],
    );

    blocTest<PolynomialBloc, PolynomialState>(
      'keeps the results when the degree is the same',
      build: createBloc,
      seed: () => solved,
      act: (bloc) => bloc.add(
        const PolynomialDegreeChanged(degree: 3, isAnyDegree: true),
      ),
      expect: () => [solved.copyWith(isAnyDegree: true)],
    );

    blocTest<PolynomialBloc, PolynomialState>(
      'ignores degrees that are too low or too high',
      build: createBloc,
      act: (bloc) => bloc
        ..add(const PolynomialDegreeChanged(degree: 0, isAnyDegree: true))
        ..add(const PolynomialDegreeChanged(degree: 9, isAnyDegree: true)),
      expect: () => <PolynomialState>[],
    );

    blocTest<PolynomialBloc, PolynomialState>(
      'clears everything except the degree',
      build: createBloc,
      seed: () => solved.copyWith(
        isAnyDegree: true,
        invalidPowers: {3},
        hasFailed: true,
      ),
      act: (bloc) => bloc.add(const PolynomialCleared()),
      expect: () => [const PolynomialState(degree: 3, isAnyDegree: true)],
    );

    blocTest<PolynomialBloc, PolynomialState>(
      'solves a valid equation and saves it in the history',
      build: createBloc,
      seed: () => typed,
      act: (bloc) => bloc.add(const PolynomialSubmitted()),
      expect: () => [solved],
      verify: (_) {
        verify(() => solver.solve(values)).called(1);
        verifyNoMoreInteractions(solver);
        verify(() => historyRepository.add(entry)).called(1);
      },
    );

    blocTest<PolynomialBloc, PolynomialState>(
      'solves the initial equation immediately',
      build: () => PolynomialBloc(
        historyRepository: historyRepository,
        solver: solver,
        initialState: typed,
      ),
      // The solution is in the first state, which isn't emitted.
      expect: () => <PolynomialState>[],
      verify: (bloc) {
        expect(bloc.state, solved);
        verify(() => solver.solve(values)).called(1);
        verify(() => historyRepository.add(entry)).called(1);
      },
    );

    blocTest<PolynomialBloc, PolynomialState>(
      'saves nothing when the roots cannot be calculated',
      setUp: () => when(() => solver.solve(any())).thenReturn(null),
      build: createBloc,
      seed: () => solved,
      act: (bloc) => bloc.add(const PolynomialSubmitted()),
      expect: () => [typed.copyWith(hasFailed: true)],
      verify: (_) {
        verify(() => solver.solve(values)).called(1);
        verifyZeroInteractions(historyRepository);
      },
    );

    blocTest<PolynomialBloc, PolynomialState>(
      'marks the coefficients that are not valid instead of solving',
      build: createBloc,
      seed: () => const PolynomialState(texts: {2: '0', 1: '2', 0: 'a'}),
      act: (bloc) => bloc.add(const PolynomialSubmitted()),
      expect: () => const [
        PolynomialState(
          texts: {2: '0', 1: '2', 0: 'a'},
          invalidPowers: {2, 0},
        ),
      ],
      verify: (_) {
        verifyZeroInteractions(solver);
        verifyZeroInteractions(historyRepository);
      },
    );
  });
}
