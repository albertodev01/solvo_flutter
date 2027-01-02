import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solvo_app/core/navigation/app_destination.dart';
import 'package:solvo_app/features/integral/bloc/integral_event.dart';
import 'package:solvo_app/features/integral/bloc/integral_state.dart';
import 'package:solvo_app/features/integral/model/integral_field.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template integral_bloc}
/// Reads an integral typed by the user and calculates it with every rule.
///
/// It only calculates when the user asks for it. Editing the function, a bound
/// or the number of intervals removes the solution, so the results on screen
/// always belong to the current input. Changing the rule keeps it, because it
/// already has the results of every rule.
///
/// Every integral that the user submits goes in the history, unless the result
/// of the selected rule may be wrong.
/// {@endtemplate}
class IntegralBloc extends Bloc<IntegralEvent, IntegralState> {
  /// {@macro integral_bloc}
  ///
  /// When [initialState] isn't null, its integral is calculated immediately.
  /// The first state already has the solution, instead of getting it from an
  /// event, because the page would appear without it for one frame.
  ///
  /// It only goes in the history when the user asks to calculate it: opening a
  /// link or a past calculation must not change the history.
  new({
    required this._historyRepository,
    this._solver = const IntegralSolver(),
    IntegralState? initialState,
  }) : super(
         initialState == null
             ? const IntegralState()
             : _solve(initialState, _solver),
       ) {
    on<IntegralFieldEdited>(_onFieldEdited);
    on<IntegralRuleSelected>(_onRuleSelected);
    on<IntegralIntervalsChanged>(_onIntervalsChanged);
    on<IntegralSubmitted>(_onSubmitted);
  }

  final HistoryRepository _historyRepository;
  final IntegralSolver _solver;

  void _onFieldEdited(IntegralFieldEdited event, Emitter<IntegralState> emit) {
    final IntegralFieldEdited(:field, :text) = event;

    emit(
      state.copyWith(
        functionText: field == IntegralField.function ? text : null,
        lowerText: field == IntegralField.lowerBound ? text : null,
        upperText: field == IntegralField.upperBound ? text : null,
        invalidFields: state.invalidFields.difference({field}),
        solution: () => null,
      ),
    );
  }

  void _onRuleSelected(
    IntegralRuleSelected event,
    Emitter<IntegralState> emit,
  ) {
    emit(state.copyWith(rule: event.rule));
  }

  void _onIntervalsChanged(
    IntegralIntervalsChanged event,
    Emitter<IntegralState> emit,
  ) {
    emit(
      state.copyWith(
        intervals: event.intervals,
        solution: () => null,
      ),
    );
  }

  Future<void> _onSubmitted(
    IntegralSubmitted event,
    Emitter<IntegralState> emit,
  ) {
    emit(_solve(state, _solver));
    return _save();
  }

  /// Adds the solution to the history, if there is a result to trust.
  Future<void> _save() async {
    final entry = _historyEntryOf(state);
    if (entry != null) {
      await _historyRepository.add(entry);
    }
  }

  /// Calculates the integral typed in [state], or finds what isn't valid.
  static IntegralState _solve(IntegralState state, IntegralSolver solver) {
    final IntegralState(:functionText, :lowerText, :upperText) = state;
    final integral = DefiniteIntegral.tryParse(
      functionText: functionText,
      lowerText: lowerText,
      upperText: upperText,
    );
    final solution = integral == null
        ? null
        : solver.solve(integral, intervals: state.intervals);

    return state.copyWith(
      invalidFields: {
        if (ExpressionEvaluator.tryParse(functionText) == null)
          IntegralField.function,
        if (lowerText.toNumber() == null) IntegralField.lowerBound,
        if (upperText.toNumber() == null) IntegralField.upperBound,
      },
      solution: () => solution,
    );
  }

  /// What to save of [state], or null when there is no result to trust.
  static HistoryEntry? _historyEntryOf(IntegralState state) {
    final IntegralState(:rule, :solution) = state;
    if (solution == null || !solution.isReliableFor(rule)) {
      return null;
    }

    final integral = solution.integral;
    return HistoryEntry(
      tool: AppDestination.integral.name,
      input:
          '∫ ${integral.functionLabel} dx, '
          '[${integral.lowerLabel}, ${integral.upperLabel}]',
      result: solution.resultOf(rule),
      parameters: state.toParameters(),
    );
  }
}
