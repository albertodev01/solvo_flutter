import 'package:solvo_app/app/app.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

/// Creates a past calculation, which is different for every [index].
HistoryEntry createHistoryEntry(int index) {
  return HistoryEntry(
    tool: AppDestination.polynomial.name,
    input: 'x³ - 2x² - 5x + $index = 0',
    result: '-2.0000000001, 1.0000000001, 3.000000000$index',
  );
}

/// Creates a history with [count] calculations, which is only in memory. The
/// newest one has the highest index.
Future<HistoryRepository> createHistory({
  int count = HistoryRepository.maxEntries,
}) async {
  final repository = HistoryRepository(
    storage: MemoryStorage(),
    onSaveError: Error.throwWithStackTrace,
  );
  for (var index = 0; index < count; index++) {
    await repository.add(createHistoryEntry(index));
  }
  return repository;
}
