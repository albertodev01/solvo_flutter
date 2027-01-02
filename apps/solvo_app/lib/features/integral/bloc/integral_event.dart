/// @docImport 'package:solvo_app/features/integral/bloc/integral_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/integral/model/integral_field.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template integral_event}
/// Base event class for the [IntegralBloc] bloc.
/// {@endtemplate}
sealed class IntegralEvent extends Equatable {
  /// {@macro integral_event}
  const new();
}

/// {@template integral_field_edited}
/// Event called when the user types the function or one of the bounds.
/// {@endtemplate}
class IntegralFieldEdited extends IntegralEvent {
  /// {@macro integral_field_edited}
  const new({
    required this.field,
    required this.text,
  });

  /// {@macro integral_field}
  final IntegralField field;

  /// What the field contains now.
  final String text;

  @override
  List<Object?> get props => [field, text];
}

/// {@template integral_rule_selected}
/// Event called when the user chooses the rule of the main result.
/// {@endtemplate}
class IntegralRuleSelected extends IntegralEvent {
  /// {@macro integral_rule_selected}
  const new({
    required this.rule,
  });

  /// How the integral is approximated.
  final IntegrationRule rule;

  @override
  List<Object?> get props => [rule];
}

/// {@template integral_intervals_changed}
/// Event called when the user changes the number of intervals.
/// {@endtemplate}
class IntegralIntervalsChanged extends IntegralEvent {
  /// {@macro integral_intervals_changed}
  const new({
    required this.intervals,
  });

  /// The new number of intervals, which must be positive and even.
  final int intervals;

  @override
  List<Object?> get props => [intervals];
}

/// {@template integral_submitted}
/// Event called when the user asks for the value of the integral.
/// {@endtemplate}
class IntegralSubmitted extends IntegralEvent {
  /// {@macro integral_submitted}
  const new();

  @override
  List<Object?> get props => [];
}
