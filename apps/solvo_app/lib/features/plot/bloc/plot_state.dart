/// @docImport 'package:solvo_app/features/plot/bloc/plot_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/plot/model/plot_function.dart';
import 'package:solvo_app/features/plot/model/plot_trace.dart';

/// {@template plot_state}
/// The state of the [PlotBloc] bloc.
/// {@endtemplate}
class PlotState extends Equatable {
  /// {@macro plot_state}
  const new({
    this.functions = const [],
    this.nextId = 0,
    this.trace,
  });

  /// The functions, in the order they were added.
  final List<PlotFunction> functions;

  /// The [PlotFunction.id] of the next function to add.
  ///
  /// It only grows, so that a new field can't take the text of a removed one.
  final int nextId;

  /// The point the user is reading, or null when there is none.
  final PlotTrace? trace;

  /// Whether there is no room for another function.
  bool get isFull => functions.length >= PlotFunction.maxCount;

  /// Creates a copy of this object with the given fields replaced.
  ///
  /// [trace] is a function so that it can be replaced with null.
  PlotState copyWith({
    List<PlotFunction>? functions,
    int? nextId,
    PlotTrace? Function()? trace,
  }) {
    return PlotState(
      functions: functions ?? this.functions,
      nextId: nextId ?? this.nextId,
      trace: trace == null ? this.trace : trace(),
    );
  }

  @override
  List<Object?> get props => [
    functions,
    nextId,
    trace,
  ];
}
