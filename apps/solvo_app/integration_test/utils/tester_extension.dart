import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/app/app.dart';
import 'package:solvo_app/bootstrap.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// Extension methods on [WidgetTester], to use the application like a user.
extension TesterExtension on WidgetTester {
  /// The strings in the language of the application.
  AppLocalizations get l10n => element(find.byType(AppShell)).l10n;

  /// Starts the application, which saves its data in [folder].
  ///
  /// The size is always the default one of the macOS window, because on some
  /// computers it opens narrower, and the pages have the layout for phones.
  Future<void> startApp(Directory folder) async {
    view.physicalSize = const Size(800, 600) * view.devicePixelRatio;
    addTearDown(view.resetPhysicalSize);

    await bootstrap(
      openStorage: () => HydratedStorage.build(
        storageDirectory: HydratedStorageDirectory(folder.path),
      ),
      child: const SolvoAppView(),
    );
    await pumpAndSettle();
  }

  /// Closes the application and its storage, which can then be opened again.
  Future<void> closeApp() async {
    await pumpWidget(const SizedBox.shrink());
    await HydratedBloc.storage.close();
  }

  /// Scrolls to the widget found by [finder] and taps it.
  Future<void> scrollAndTap(Finder finder) async {
    await ensureVisible(finder);
    await pumpAndSettle();
    await tap(finder);
    await pumpAndSettle();
  }

  /// Opens the tool at [index] among the cards of the home page.
  Future<void> openTool(int index) {
    return scrollAndTap(find.byType(ToolCard).at(index));
  }

  /// Goes back to the home page from the navigation.
  Future<void> goHome() => scrollAndTap(find.text(l10n.destinationHome).first);

  /// Types each of the [texts] in the fields of the page, in order, then taps
  /// the button with the given [label].
  Future<void> submit(List<String> texts, {required String label}) async {
    for (final (index, text) in texts.indexed) {
      await enterText(find.byType(TextField).at(index), text);
    }
    await pumpAndSettle();
    await scrollAndTap(find.widgetWithText(SolvoButton, label));
  }
}
