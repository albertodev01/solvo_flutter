/// @docImport 'package:solvo_app/features/system/bloc/system_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/core/matrices/matrix_position.dart';
import 'package:solvo_app/features/system/model/system_field.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template system_event}
/// Base event class for the [SystemBloc] bloc.
/// {@endtemplate}
sealed class SystemEvent extends Equatable {
  /// {@macro system_event}
  const new();
}

/// {@template system_size_changed}
/// Event called when the user changes the number of equations.
/// {@endtemplate}
class SystemSizeChanged extends SystemEvent {
  /// {@macro system_size_changed}
  const new({
    required this.size,
  });

  /// The new number of equations and of unknowns.
  final int size;

  @override
  List<Object?> get props => [size];
}

/// {@template system_cell_edited}
/// Event called when the user types in a cell of the augmented matrix.
/// {@endtemplate}
class SystemCellEdited extends SystemEvent {
  /// {@macro system_cell_edited}
  const new({
    required this.position,
    required this.text,
  });

  /// The place of the cell.
  final MatrixPosition position;

  /// What the cell contains now.
  final String text;

  @override
  List<Object?> get props => [position, text];
}

/// {@template system_cell_selected}
/// Event called when the user starts or stops editing a cell on phones.
/// {@endtemplate}
class SystemCellSelected extends SystemEvent {
  /// {@macro system_cell_selected}
  const new({
    required this.position,
  });

  /// The place of the cell, or null when the user is done.
  final MatrixPosition? position;

  @override
  List<Object?> get props => [position];
}

/// {@template system_method_selected}
/// Event called when the user chooses another method.
/// {@endtemplate}
class SystemMethodSelected extends SystemEvent {
  /// {@macro system_method_selected}
  const new({
    required this.method,
  });

  /// How the system is solved.
  final SystemMethod method;

  @override
  List<Object?> get props => [method];
}

/// {@template system_field_edited}
/// Event called when the user types one of the settings of the iterative
/// methods.
/// {@endtemplate}
class SystemFieldEdited extends SystemEvent {
  /// {@macro system_field_edited}
  const new({
    required this.field,
    required this.text,
  });

  /// {@macro system_field}
  final SystemField field;

  /// What the field contains now.
  final String text;

  @override
  List<Object?> get props => [field, text];
}

/// {@template system_start_edited}
/// Event called when the user types the starting value of an unknown.
/// {@endtemplate}
class SystemStartEdited extends SystemEvent {
  /// {@macro system_start_edited}
  const new({
    required this.index,
    required this.text,
  });

  /// The index of the unknown, starting from 0.
  final int index;

  /// What the field contains now.
  final String text;

  @override
  List<Object?> get props => [index, text];
}

/// {@template system_submitted}
/// Event called when the user asks for the solution.
/// {@endtemplate}
class SystemSubmitted extends SystemEvent {
  /// {@macro system_submitted}
  const new();

  @override
  List<Object?> get props => [];
}
