import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solvo_app/features/app/extensions/string_extension.dart';
import 'package:solvo_app/features/app/model/app_destination.dart';
import 'package:solvo_app/features/app/model/expression_evaluator.dart';
import 'package:solvo_app/features/integral/bloc/integral_event.dart';
import 'package:solvo_app/features/integral/bloc/integral_state.dart';
import 'package:solvo_app/features/integral/model/definite_integral.dart';
import 'package:solvo_app/features/integral/model/integral_field.dart';
import 'package:solvo_app/features/integral/model/integral_solution.dart';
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
  new({
    required this._historyRepository,
    this._solver = const IntegralSolver(),
  }) : super(const IntegralState()) {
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
  ) async {
    final IntegralState(:functionText, :lowerText, :upperText) = state;
    final integral = DefiniteIntegral.tryParse(
      functionText: functionText,
      lowerText: lowerText,
      upperText: upperText,
    );
    final solution = integral == null
        ? null
        : _solver.solve(integral, intervals: state.intervals);
    final entry = solution == null ? null : _historyEntryOf(solution);

    emit(
      state.copyWith(
        invalidFields: {
          if (ExpressionEvaluator.tryParse(functionText) == null)
            IntegralField.function,
          if (lowerText.toNumber() == null) IntegralField.lowerBound,
          if (upperText.toNumber() == null) IntegralField.upperBound,
        },
        solution: () => solution,
      ),
    );

    if (entry != null) {
      await _historyRepository.add(entry);
    }
  }

  /// What to save of [solution], or null when there is no result to trust.
  HistoryEntry? _historyEntryOf(IntegralSolution solution) {
    final IntegralSolution(:integral, :isReliable, :values) = solution;
    final IntegralState(:rule, :intervals) = state;
    if (!isReliable || !values.containsKey(rule)) {
      return null;
    }

    return HistoryEntry(
      tool: AppDestination.integral.name,
      input:
          '∫ ${integral.functionLabel} dx, '
          '[${integral.lowerLabel}, ${integral.upperLabel}]',
      result: solution.resultOf(rule),
      parameters: {
        'f': state.functionText,
        'a': state.lowerText,
        'b': state.upperText,
        'rule': rule.name,
        'n': '$intervals',
      },
    );
  }
}
