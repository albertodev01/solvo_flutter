/// @docImport 'package:solvo_app/features/nonlinear/bloc/nonlinear_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/nonlinear/model/nonlinear_field.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template nonlinear_event}
/// Base event class for the [NonlinearBloc] bloc.
/// {@endtemplate}
sealed class NonlinearEvent extends Equatable {
  /// {@macro nonlinear_event}
  const new();
}

/// {@template nonlinear_field_edited}
/// Event called when the user types in one of the fields.
/// {@endtemplate}
class NonlinearFieldEdited extends NonlinearEvent {
  /// {@macro nonlinear_field_edited}
  const new({
    required this.field,
    required this.text,
  });

  /// {@macro nonlinear_field}
  final NonlinearField field;

  /// What the field contains now.
  final String text;

  @override
  List<Object?> get props => [field, text];
}

/// {@template nonlinear_method_selected}
/// Event called when the user chooses how to solve the equation.
/// {@endtemplate}
class NonlinearMethodSelected extends NonlinearEvent {
  /// {@macro nonlinear_method_selected}
  const new({
    required this.method,
  });

  /// How the root is found.
  final RootMethod method;

  @override
  List<Object?> get props => [method];
}

/// {@template nonlinear_submitted}
/// Event called when the user asks for the root.
/// {@endtemplate}
class NonlinearSubmitted extends NonlinearEvent {
  /// {@macro nonlinear_submitted}
  const new();

  @override
  List<Object?> get props => [];
}
