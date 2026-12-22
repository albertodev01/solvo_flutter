import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/home/home.dart';

import '../../../utils/tester_extension.dart';

void main() {
  group('SolvoAppView', () {
    Future<void> pumpWithDeviceLocale(WidgetTester tester, Locale locale) {
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      return tester.pumpSolvoApp();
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
  });
}
