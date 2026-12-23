import 'package:hydrated_bloc/hydrated_bloc.dart';

/// {@template memory_storage}
/// A [Storage] that forgets everything when the application is closed.
///
/// It stands in for the storage of the device when that can't be opened.
/// {@endtemplate}
class MemoryStorage implements Storage {
  /// {@macro memory_storage}
  new();

  final _values = <String, dynamic>{};

  @override
  dynamic read(String key) => _values[key];

  @override
  Future<void> write(String key, Object? value) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }

  @override
  Future<void> clear() async => _values.clear();

  @override
  Future<void> close() async {}
}
