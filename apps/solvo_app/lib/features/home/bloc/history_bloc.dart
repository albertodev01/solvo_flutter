import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solvo_app/features/app/model/app_destination.dart';
import 'package:solvo_app/features/home/bloc/history_event.dart';
import 'package:solvo_app/features/home/bloc/history_state.dart';
import 'package:solvo_app/features/home/model/history_item.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

/// {@template history_bloc}
/// Follows the history, which the tools fill through the [HistoryRepository],
/// and deletes it when the user asks for it.
/// {@endtemplate}
class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  /// {@macro history_bloc}
  new({
    required this._historyRepository,
  }) : super(const HistoryState()) {
    on<HistoryStarted>(_onStarted);
    on<HistoryCleared>(_onCleared);
  }

  final HistoryRepository _historyRepository;

  Future<void> _onStarted(
    HistoryStarted event,
    Emitter<HistoryState> emit,
  ) {
    emit(
      _stateWith(
        _historyRepository.entries,
      ),
    );

    return emit.forEach(
      _historyRepository.changes,
      onData: _stateWith,
    );
  }

  Future<void> _onCleared(
    HistoryCleared event,
    Emitter<HistoryState> emit,
  ) {
    return _historyRepository.clear();
  }

  HistoryState _stateWith(List<HistoryEntry> entries) {
    return state.copyWith(
      items: entries.map(_itemOf).nonNulls.toList(),
    );
  }

  HistoryItem? _itemOf(HistoryEntry entry) {
    final tool = AppDestination.values.asNameMap()[entry.tool];
    return tool == null ? null : (tool: tool, entry: entry);
  }
}
