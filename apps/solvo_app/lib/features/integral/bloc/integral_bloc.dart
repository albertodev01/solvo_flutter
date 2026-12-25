import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solvo_app/features/app/extensions/string_extension.dart';
import 'package:solvo_app/features/app/model/expression_evaluator.dart';
import 'package:solvo_app/features/integral/bloc/integral_event.dart';
import 'package:solvo_app/features/integral/bloc/integral_state.dart';
import 'package:solvo_app/features/integral/model/definite_integral.dart';
import 'package:solvo_app/features/integral/model/integral_field.dart';
import 'package:solvo_app/features/integral/model/integral_solver.dart';

/// {@template integral_bloc}
/// Reads an integral typed by the user and calculates it with every rule.
///
/// It only calculates when the user asks for it. Editing the function, a bound
/// or the number of intervals removes the solution, so the results on screen
/// always belong to the current input. Changing the rule keeps it, because it
/// already has the results of every rule.
/// {@endtemplate}
class IntegralBloc extends Bloc<IntegralEvent, IntegralState> {
  /// {@macro integral_bloc}
  new({
    this._solver = const IntegralSolver(),
  }) : super(const IntegralState()) {
    on<IntegralFieldEdited>(_onFieldEdited);
    on<IntegralRuleSelected>(_onRuleSelected);
    on<IntegralIntervalsChanged>(_onIntervalsChanged);
    on<IntegralSubmitted>(_onSubmitted);
  }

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

  void _onSubmitted(IntegralSubmitted event, Emitter<IntegralState> emit) {
    final IntegralState(:functionText, :lowerText, :upperText) = state;
    final integral = DefiniteIntegral.tryParse(
      functionText: functionText,
      lowerText: lowerText,
      upperText: upperText,
    );

    emit(
      state.copyWith(
        invalidFields: {
          if (ExpressionEvaluator.tryParse(functionText) == null)
            IntegralField.function,
          if (lowerText.toNumber() == null) IntegralField.lowerBound,
          if (upperText.toNumber() == null) IntegralField.upperBound,
        },
        solution: () => integral == null
            ? null
            : _solver.solve(integral, intervals: state.intervals),
      ),
    );
  }
}
