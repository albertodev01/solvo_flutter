import 'dart:io';

import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:test/test.dart';

class _MockStorage extends Mock implements Storage;

void main() {
  const storageKey = 'history';

  HistoryEntry createEntry(int index, {String tool = 'integral'}) {
    return HistoryEntry(
      tool: tool,
      input: 'input $index',
      result: 'result $index',
      parameters: {'index': '$index'},
    );
  }

  List<Object> toJson(List<HistoryEntry> entries) {
    return entries.map((entry) => entry.toJson()).toList();
  }

  group('HistoryRepository', () {
    late Storage storage;
    late List<Object> saveErrors;

    setUp(() {
      saveErrors = [];
      storage = _MockStorage();
      when(() => storage.read(any())).thenReturn(null);
      when(
        () => storage.write(any(), any<dynamic>()),
      ).thenAnswer((_) async {});
    });

    HistoryRepository createRepository() {
      final repository = HistoryRepository(
        storage: storage,
        onSaveError: (error, _) => saveErrors.add(error),
      );
      addTearDown(repository.close);
      return repository;
    }

    test('is empty when nothing was saved', () {
      expect(createRepository().entries, isEmpty);
      verify(() => storage.read(storageKey)).called(1);
    });

    test('is empty when what was saved is not a list', () {
      when(() => storage.read(storageKey)).thenReturn('history');

      expect(createRepository().entries, isEmpty);
      verify(() => storage.read(storageKey)).called(1);
    });

    test('restores the saved entries, without those it cannot read', () {
      when(() => storage.read(storageKey)).thenReturn(<dynamic>[
        createEntry(2).toJson(),
        {'tool': 'integral'},
        null,
        createEntry(1).toJson(),
      ]);

      expect(createRepository().entries, [createEntry(2), createEntry(1)]);
      verify(() => storage.read(storageKey)).called(1);
    });

    test('puts new entries first, emits them and saves them', () async {
      final repository = createRepository();
      final expectation = expectLater(
        repository.changes,
        emitsInOrder([
          [createEntry(1)],
          [createEntry(2), createEntry(1)],
        ]),
      );

      await repository.add(createEntry(1));
      await repository.add(createEntry(2));

      await expectation;
      expect(repository.entries, [createEntry(2), createEntry(1)]);
      verifyInOrder([
        () => storage.write(storageKey, toJson([createEntry(1)])),
        () => storage.write(
          storageKey,
          toJson([createEntry(2), createEntry(1)]),
        ),
      ]);
    });

    test('keeps only the most recent entries', () async {
      final repository = createRepository();

      for (var index = 0; index < 12; index++) {
        await repository.add(createEntry(index));
      }

      expect(HistoryRepository.maxEntries, 10);
      expect(
        repository.entries,
        List.generate(10, (index) => createEntry(11 - index)),
      );
    });

    test('replaces the entry with the same input in the same tool', () async {
      final repository = createRepository();
      const repeated = HistoryEntry(
        tool: 'integral',
        input: 'input 1',
        result: 'more precise',
      );

      await repository.add(createEntry(1));
      await repository.add(createEntry(1, tool: 'matrix'));
      await repository.add(createEntry(2));
      await repository.add(repeated);

      expect(repository.entries, [
        repeated,
        createEntry(2),
        createEntry(1, tool: 'matrix'),
      ]);
    });

    test('removes every entry, also from the storage', () async {
      final repository = createRepository();
      await repository.add(createEntry(1));
      final expectation = expectLater(repository.changes, emits(isEmpty));

      await repository.clear();

      await expectation;
      expect(repository.entries, isEmpty);
      verify(() => storage.write(storageKey, <Object>[])).called(1);
    });

    test('does not let others modify the entries', () async {
      final repository = createRepository();
      await repository.add(createEntry(1));

      expect(repository.entries.clear, throwsUnsupportedError);
    });

    test('keeps a new entry and reports the error when saving fails', () async {
      const error = FileSystemException('disk full');
      when(
        () => storage.write(any(), any<dynamic>()),
      ).thenAnswer((_) async => throw error);
      final repository = createRepository();

      await repository.add(createEntry(1));
      expect(repository.entries, [createEntry(1)]);
      expect(saveErrors, [error]);

      await repository.clear();
      expect(repository.entries, isEmpty);
      expect(saveErrors, [error, error]);
    });

    test('restores what was saved on the device after a restart', () async {
      final directory = Directory.systemTemp.createTempSync('solvo_history');

      addTearDown(() => directory.deleteSync(recursive: true));
      final storageDirectory = HydratedStorageDirectory(directory.path);

      storage = await HydratedStorage.build(storageDirectory: storageDirectory);
      await createRepository().add(createEntry(1));
      await storage.close();

      storage = await HydratedStorage.build(storageDirectory: storageDirectory);
      addTearDown(storage.close);

      expect(createRepository().entries, [createEntry(1)]);
    });
  });
}
