import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:solvo_app/bootstrap.dart';
import 'package:solvo_app/features/app/app.dart';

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
