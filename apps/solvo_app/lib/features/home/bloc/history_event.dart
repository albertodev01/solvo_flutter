/// @docImport 'package:solvo_app/features/home/bloc/history_bloc.dart';
library;

import 'package:equatable/equatable.dart';

/// {@template history_event}
/// Base event class for the [HistoryBloc] bloc.
/// {@endtemplate}
sealed class HistoryEvent extends Equatable {
  /// {@macro history_event}
  const new();
}

/// {@template history_started}
/// Event called to show the history and follow its changes.
/// {@endtemplate}
class HistoryStarted extends HistoryEvent {
  /// {@macro history_started}
  const new();

  @override
  List<Object?> get props => [];
}

/// {@template history_cleared}
/// Event called when the user confirms that the history must be deleted.
/// {@endtemplate}
class HistoryCleared extends HistoryEvent {
  /// {@macro history_cleared}
  const new();

  @override
  List<Object?> get props => [];
}
