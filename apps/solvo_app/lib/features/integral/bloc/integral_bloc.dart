import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solvo_app/features/app/extensions/string_extension.dart';
import 'package:solvo_app/features/app/model/app_destination.dart';
import 'package:solvo_app/features/app/model/expression_evaluator.dart';
import 'package:solvo_app/features/integral/bloc/integral_event.dart';
import 'package:solvo_app/features/integral/bloc/integral_state.dart';
import 'package:solvo_app/features/integral/model/definite_integral.dart';
import 'package:solvo_app/features/integral/model/integral_field.dart';
import 'package:solvo_app/features/integral/model/integral_solver.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

/// {@template integral_bloc}
/// Reads an integral typed by the user and calculates it with every rule.
///
/// It only calculates when the user asks for it. Editing the function, a bound
/// or the number of intervals removes the solution, so the results on screen
/// always belong to the current input. Changing the rule keeps it, because it
/// already has the results of every rule.
///
/// Every integral that is solved goes in the history, unless the result may be
/// wrong.
/// {@endtemplate}
class IntegralBloc extends Bloc<IntegralEvent, IntegralState> {
  /// {@macro integral_bloc}
  ///
  /// When [initialState] isn't null, its integral is calculated immediately.
  /// The first state already has the solution, instead of getting it from an
  /// event, because the page would appear without it for one frame.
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

    if (initialState != null) {
      unawaited(_save());
    }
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
    if (solution == null ||
        !solution.isReliable ||
        !solution.values.containsKey(rule)) {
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
