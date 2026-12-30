import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:solvo_app/app/app.dart';
import 'package:solvo_app/bootstrap.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

/// A storage without any space left.
class _FullStorage extends MemoryStorage {
  static const error = FileSystemException('disk full');

  @override
  Future<void> write(String key, Object? value) async => throw error;
}

void main() {
  group('bootstrap', () {
    tearDown(() => HydratedBloc.storage = null);

    testWidgets('provides the router above the application', (tester) async {
      AppRouter? router;

      await bootstrap(
        openStorage: () async => MemoryStorage(),
        child: Builder(
          builder: (context) {
            router = context.read<AppRouter>();
            return const SizedBox.shrink();
          },
        ),
      );
      await tester.pump();

      expect(router, isNotNull);
    });

    testWidgets('saves the state of blocs in the given storage', (
      tester,
    ) async {
      final storage = MemoryStorage();

      await bootstrap(
        openStorage: () async => storage,
        child: const SizedBox.shrink(),
      );

      expect(HydratedBloc.storage, same(storage));
    });

    testWidgets('provides the history saved in the given storage', (
      tester,
    ) async {
      const entry = HistoryEntry(
        tool: 'integral',
        input: '∫ x dx, [0, 1]',
        result: '≈ 0.5',
      );
      final storage = MemoryStorage();
      await HistoryRepository(
        storage: storage,
        onSaveError: Error.throwWithStackTrace,
      ).add(entry);
      HistoryRepository? repository;

      await bootstrap(
        openStorage: () async => storage,
        child: Builder(
          builder: (context) {
            repository = context.read<HistoryRepository>();
            return const SizedBox.shrink();
          },
        ),
      );
      await tester.pump();
      expect(repository?.entries, [entry]);

      // Closes the repository together with the application.
      await tester.pumpWidget(const SizedBox.shrink());
      await expectLater(repository?.changes, emitsDone);
    });

    testWidgets('keeps and reports a calculation that can not be saved', (
      tester,
    ) async {
      const entry = HistoryEntry(tool: 'integral', input: 'x', result: '1');
      late HistoryRepository repository;
      await bootstrap(
        openStorage: () async => _FullStorage(),
        child: Builder(
          builder: (context) {
            repository = context.read<HistoryRepository>();
            return const SizedBox.shrink();
          },
        ),
      );
      await tester.pump();

      await expectLater(repository.add(entry), completes);

      expect(tester.takeException(), _FullStorage.error);
      expect(repository.entries, [entry]);
    });

    testWidgets('starts even when the storage is not available', (
      tester,
    ) async {
      const error = FileSystemException('lock failed');

      await bootstrap(
        openStorage: () async => throw error,
        child: const SizedBox(key: Key('child')),
      );
      await tester.pump();

      expect(tester.takeException(), error);
      expect(HydratedBloc.storage, isA<MemoryStorage>());
      expect(find.byKey(const Key('child')), findsOneWidget);
    });
  });
}
