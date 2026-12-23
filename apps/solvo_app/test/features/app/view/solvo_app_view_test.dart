import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/tester_extension.dart';

void main() {
  group('SolvoAppView', () {
    Future<void> pumpWithDeviceLocale(WidgetTester tester, Locale locale) {
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      return tester.pumpSolvoApp();
    }

    Brightness brightness(WidgetTester tester) {
      return Theme.of(tester.element(find.byType(HomeView))).brightness;
    }

    testWidgets('opens the home page', (tester) async {
      await tester.pumpSolvoApp();

      expect(find.byType(HomeView), findsOneWidget);
    });

    testWidgets('follows the language of the device', (tester) async {
      await pumpWithDeviceLocale(tester, const Locale('it', 'IT'));

      expect(find.text('Cosa vuoi esplorare?'), findsOneWidget);
    });

    testWidgets('falls back to English', (tester) async {
      await pumpWithDeviceLocale(tester, const Locale('de', 'DE'));

      expect(find.text(tester.l10n.homeTitle), findsOneWidget);
    });

    testWidgets('follows the theme of the device until one is picked', (
      tester,
    ) async {
      final dispatcher = tester.platformDispatcher;
      addTearDown(dispatcher.clearPlatformBrightnessTestValue);
      dispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpSolvoApp();
      expect(brightness(tester), Brightness.light);

      dispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(brightness(tester), Brightness.dark);

      await tester.tap(find.byType(SolvoToggle));
      await tester.pumpAndSettle();
      expect(brightness(tester), Brightness.light);
    });

    testWidgets('remembers the theme after a restart', (tester) async {
      final storage = MemoryStorage();
      await tester.pumpSolvoApp(storage: storage);
      await tester.tap(find.byType(SolvoToggle));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());

      await tester.pumpSolvoApp(storage: storage);

      expect(brightness(tester), Brightness.dark);
    });
  });
}
