import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/app/app.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_app/l10n/generated/app_localizations_en.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

/// The size of a phone.
const phoneSize = Size(390, 844);

/// The size of a tablet.
const tabletSize = Size(834, 1112);

/// The size of a desktop window.
const desktopSize = Size(1440, 900);

/// Extension methods on [WidgetTester].
extension TesterExtension on WidgetTester {
  /// The English strings.
  AppLocalizations get l10n => AppLocalizationsEn();

  /// Resizes the window until the end of the test.
  void setWindowSize(Size size) {
    view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(view.reset);
  }

  /// Scrolls the page down to [finder], also when it isn't built yet.
  ///
  /// It doesn't drag, because a graph below the finger would move instead.
  Future<void> scrollPageTo(Finder finder) async {
    final page = state<ScrollableState>(find.byType(Scrollable).first);
    final position = page.position;
    while (finder.evaluate().isEmpty &&
        position.pixels < position.maxScrollExtent) {
      position.jumpTo(
        math.min(position.pixels + 300, position.maxScrollExtent),
      );
      await pump();
    }

    await ensureVisible(finder);
    await pumpAndSettle();
  }

  /// Starts the whole application at [location].
  ///
  /// Pass the same [storage] again to simulate a restart: by default, nothing
  /// was saved before.
  Future<void> pumpSolvoApp({
    String location = homePagePath,
    Storage? storage,
  }) async {
    final appStorage = storage ?? MemoryStorage();
    HydratedBloc.storage = appStorage;
    addTearDown(() => HydratedBloc.storage = null);

    await pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AppRouter>(
            create: (_) => AppRouter(initialLocation: location),
          ),
          RepositoryProvider<HistoryRepository>(
            create: (_) => HistoryRepository(
              storage: appStorage,
              onSaveError: Error.throwWithStackTrace,
            ),
            dispose: (repository) => repository.close(),
          ),
        ],
        // A constant would never run the constructor, which coverage counts.
        // ignore: prefer_const_constructors
        child: SolvoAppView(),
      ),
    );
    await pumpAndSettle();
  }
}
