import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_app/l10n/generated/app_localizations_en.dart';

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

  /// Starts the whole application at [location].
  ///
  /// Pass the same [storage] again to simulate a restart: by default, nothing
  /// was saved before.
  Future<void> pumpSolvoApp({
    String location = homePagePath,
    Storage? storage,
  }) async {
    HydratedBloc.storage = storage ?? MemoryStorage();
    addTearDown(() => HydratedBloc.storage = null);

    await pumpWidget(
      RepositoryProvider<AppRouter>(
        create: (_) => AppRouter(initialLocation: location),
        // A constant would never run the constructor, which coverage counts.
        // ignore: prefer_const_constructors
        child: SolvoAppView(),
      ),
    );
    await pumpAndSettle();
  }
}
