import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solvo_app/core/navigation/app_destination.dart';
import 'package:solvo_app/features/polynomial/bloc/polynomial_event.dart';
import 'package:solvo_app/features/polynomial/bloc/polynomial_state.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template polynomial_bloc}
/// Reads the coefficients of a polynomial equation and solves it.
///
/// It only calculates when the user asks for it. Every change of the equation
/// removes the solution, so the results on screen always belong to the current
/// input. Every equation that the user submits and is solved goes in
/// the history.
/// {@endtemplate}
class PolynomialBloc extends Bloc<PolynomialEvent, PolynomialState> {
  /// {@macro polynomial_bloc}
  ///
  /// When [initialState] isn't null, its equation is solved immediately. The
  /// first state already has the solution, instead of getting it from an
  /// event, because the page would appear without it for one frame.
  ///
  /// It only goes in the history when the user asks to solve it: opening a
  /// link or a past calculation must not change the history.
  new({
    required this._historyRepository,
    this._solver = const PolynomialSolver(),
    PolynomialState? initialState,
  }) : super(
         initialState == null
             ? const PolynomialState()
             : _solve(initialState, _solver),
       ) {
    on<PolynomialDegreeChanged>(_onDegreeChanged);
    on<PolynomialCoefficientEdited>(_onCoefficientEdited);
    on<PolynomialCleared>(_onCleared);
    on<PolynomialSubmitted>(_onSubmitted);
  }

  final HistoryRepository _historyRepository;
  final PolynomialSolver _solver;

  void _onDegreeChanged(
    PolynomialDegreeChanged event,
    Emitter<PolynomialState> emit,
  ) {
    final PolynomialDegreeChanged(:degree, :isAnyDegree) = event;
    if (degree < PolynomialState.minDegree ||
        degree > PolynomialState.maxDegree) {
      return;
    }

    // The equation is still the same: only the way to choose its degree isn't.
    if (degree == state.degree) {
      emit(
        state.copyWith(
          isAnyDegree: isAnyDegree,
        ),
      );
      return;
    }

    emit(
      PolynomialState(
        degree: degree,
        isAnyDegree: isAnyDegree,
      ),
    );
  }

  void _onCoefficientEdited(
    PolynomialCoefficientEdited event,
    Emitter<PolynomialState> emit,
  ) {
    final PolynomialCoefficientEdited(:power, :text) = event;

    emit(
      state.copyWith(
        texts: {...state.texts, power: text},
        invalidPowers: state.invalidPowers.difference({power}),
        hasFailed: false,
        solution: () => null,
      ),
    );
  }

  void _onCleared(PolynomialCleared event, Emitter<PolynomialState> emit) {
    emit(
      state.copyWith(
        texts: const {},
        invalidPowers: const {},
        hasFailed: false,
        solution: () => null,
      ),
    );
  }

  Future<void> _onSubmitted(
    PolynomialSubmitted event,
    Emitter<PolynomialState> emit,
  ) {
    emit(_solve(state, _solver));
    return _save();
  }

  /// Adds the equation to the history, if it was solved.
  Future<void> _save() async {
    final solution = state.solution;
    if (solution != null) {
      await _historyRepository.add(
        HistoryEntry(
          tool: AppDestination.polynomial.name,
          input: solution.equationText,
          result: solution.summary,
          parameters: state.toParameters(),
        ),
      );
    }
  }

  /// Solves the equation typed in [state], or finds the coefficients that
  /// aren't valid.
  static PolynomialState _solve(
    PolynomialState state,
    PolynomialSolver solver,
  ) {
    final values = state.coefficients;
    final invalidPowers = state.powers.indexed
        .where((entry) {
          final (index, _) = entry;
          final value = values[index];
          // Without the first coefficient, the degree would be lower.
          return value == null || (index == 0 && value.isZero);
        })
        .map((entry) => entry.$2)
        .toSet();
    final solution = invalidPowers.isEmpty
        ? solver.solve(values.nonNulls.toList())
        : null;

    return state.copyWith(
      invalidPowers: invalidPowers,
      hasFailed: invalidPowers.isEmpty && solution == null,
      solution: () => solution,
    );
  }
}
