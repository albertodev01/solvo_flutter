/// @docImport 'package:solvo_app/features/matrix/bloc/matrix_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/core/matrices/matrix_position.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template matrix_event}
/// Base event class for the [MatrixBloc] bloc.
/// {@endtemplate}
sealed class MatrixEvent extends Equatable {
  /// {@macro matrix_event}
  const new();
}

/// {@template matrix_size_changed}
/// Event called when the user changes the number of rows and columns.
/// {@endtemplate}
class MatrixSizeChanged extends MatrixEvent {
  /// {@macro matrix_size_changed}
  const new({
    required this.size,
  });

  /// The new number of rows and columns.
  final int size;

  @override
  List<Object?> get props => [size];
}

/// {@template matrix_cell_edited}
/// Event called when the user types in a cell.
/// {@endtemplate}
class MatrixCellEdited extends MatrixEvent {
  /// {@macro matrix_cell_edited}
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

/// {@template matrix_cell_selected}
/// Event called when the user starts or stops editing a cell on phones.
/// {@endtemplate}
class MatrixCellSelected extends MatrixEvent {
  /// {@macro matrix_cell_selected}
  const new({
    required this.position,
  });

  /// The place of the cell, or null when the user is done.
  final MatrixPosition? position;

  @override
  List<Object?> get props => [position];
}

/// {@template matrix_decomposition_selected}
/// Event called when the user chooses which decomposition to see.
/// {@endtemplate}
class MatrixDecompositionSelected extends MatrixEvent {
  /// {@macro matrix_decomposition_selected}
  const new({
    required this.decomposition,
  });

  /// Which factors to show.
  final Decomposition decomposition;

  @override
  List<Object?> get props => [decomposition];
}

/// {@template matrix_submitted}
/// Event called when the user asks for the analysis of the matrix.
/// {@endtemplate}
class MatrixSubmitted extends MatrixEvent {
  /// {@macro matrix_submitted}
  const new();

  @override
  List<Object?> get props => [];
}
