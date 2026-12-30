import 'dart:async';

import 'package:hydrated_bloc/hydrated_bloc.dart' show Storage;
import 'package:solvo_history_repository/src/models/models.dart';

/// Called with the error thrown while saving the history on the device.
typedef SaveErrorCallback = void Function(Object error, StackTrace stackTrace);

/// {@template history_repository}
/// Keeps the most recent calculations, and saves them on the device.
///
/// The tools add their calculations here, and the pages that show them listen
/// to [changes]. Call [close] when the repository isn't needed anymore.
/// {@endtemplate}
class HistoryRepository {
  /// {@macro history_repository}
  ///
  /// It starts with the calculations found in the storage. Those that can't be
  /// read are skipped.
  ///
  /// When the device can't save a change, the error goes to `onSaveError` and
  /// the change is only kept in memory.
  new({
    required this._storage,
    required this._onSaveError,
  }) : _entries = _read(_storage);

  /// How many calculations are kept. Older ones are discarded.
  static const maxEntries = 10;

  /// Changing it would make every user lose the history.
  static const _storageKey = 'history';

  final Storage _storage;
  final SaveErrorCallback _onSaveError;
  final _changes = StreamController<List<HistoryEntry>>.broadcast();

  List<HistoryEntry> _entries;

  /// The calculations, from the newest to the oldest. The list can't be
  /// modified.
  List<HistoryEntry> get entries => _entries;

  /// Emits the new [entries] after every change.
  Stream<List<HistoryEntry>> get changes => _changes.stream;

  /// Puts [entry] before the others.
  ///
  /// It replaces the one with the same input in the same tool, if any, so that
  /// repeating a calculation doesn't fill the history with copies.
  ///
  /// [entries] changes immediately. The future completes when the device has
  /// saved it, or has failed to.
  Future<void> add(HistoryEntry entry) {
    final others = _entries.where(
      (other) => other.tool != entry.tool || other.input != entry.input,
    );

    return _update([entry, ...others]);
  }

  /// Removes every calculation, also from the device.
  Future<void> clear() => _update(const []);

  /// Stops emitting [changes].
  Future<void> close() => _changes.close();

  Future<void> _update(List<HistoryEntry> entries) async {
    _entries = List.unmodifiable(entries.take(maxEntries));
    _changes.add(_entries);

    try {
      await _storage.write(
        _storageKey,
        _entries.map((entry) => entry.toJson()).toList(),
      );
    } on Object catch (error, stackTrace) {
      _onSaveError(error, stackTrace);
    }
  }

  static List<HistoryEntry> _read(Storage storage) {
    final Object? json = storage.read(_storageKey);
    if (json is! List<Object?>) {
      return const [];
    }

    return List.unmodifiable(
      json.map(HistoryEntry.tryFromJson).nonNulls.take(maxEntries),
    );
  }
}
