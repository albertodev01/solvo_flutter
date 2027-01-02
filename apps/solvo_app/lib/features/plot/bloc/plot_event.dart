/// @docImport 'package:solvo_app/features/plot/bloc/plot_bloc.dart';
library;

import 'dart:ui' show Offset;

import 'package:equatable/equatable.dart';

/// {@template plot_event}
/// Base event class for the [PlotBloc] bloc.
/// {@endtemplate}
sealed class PlotEvent extends Equatable {
  /// {@macro plot_event}
  const new();
}

/// {@template plot_function_added}
/// Event called when the user adds a function to the plot.
/// {@endtemplate}
class PlotFunctionAdded extends PlotEvent {
  /// {@macro plot_function_added}
  const new({
    this.text = '',
  });

  /// The new function, or nothing when the user is about to type it.
  final String text;

  @override
  List<Object?> get props => [text];
}

/// {@template plot_function_edited}
/// Event called when the user types in the field of a function.
/// {@endtemplate}
class PlotFunctionEdited extends PlotEvent {
  /// {@macro plot_function_edited}
  const new({
    required this.id,
    required this.text,
  });

  /// The function to change.
  final int id;

  /// What the field contains now.
  final String text;

  @override
  List<Object?> get props => [id, text];
}

/// {@template plot_function_visibility_toggled}
/// Event called when the user shows or hides the curve of a function.
/// {@endtemplate}
class PlotFunctionVisibilityToggled extends PlotEvent {
  /// {@macro plot_function_visibility_toggled}
  const new({
    required this.id,
  });

  /// The function to show or hide.
  final int id;

  @override
  List<Object?> get props => [id];
}

/// {@template plot_function_removed}
/// Event called when the user removes a function from the plot.
/// {@endtemplate}
class PlotFunctionRemoved extends PlotEvent {
  /// {@macro plot_function_removed}
  const new({
    required this.id,
  });

  /// The function to remove.
  final int id;

  @override
  List<Object?> get props => [id];
}

/// {@template plot_empty_functions_removed}
/// Event called when the user stops editing, to remove the functions without
/// any text.
/// {@endtemplate}
class PlotEmptyFunctionsRemoved extends PlotEvent {
  /// {@macro plot_empty_functions_removed}
  const new();

  @override
  List<Object?> get props => [];
}

/// {@template plot_tapped}
/// Event called when the user taps the graph to read the value of a curve.
/// {@endtemplate}
class PlotTapped extends PlotEvent {
  /// {@macro plot_tapped}
  const new({
    required this.position,
    required this.tolerance,
  });

  /// The tapped point of the plane.
  final Offset position;

  /// How far a curve can be from [position], in the units of the plane.
  final double tolerance;

  @override
  List<Object?> get props => [position, tolerance];
}
