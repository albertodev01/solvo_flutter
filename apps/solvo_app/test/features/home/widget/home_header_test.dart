import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/home/home.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  group('HomeHeader', () {
    testWidgets('introduces the app', (tester) async {
      await tester.pumpWidget(
        const TestMaterialApp(child: HomeHeader(compact: false)),
      );

      expect(find.text(tester.l10n.homeTitle), findsOneWidget);
      expect(find.text(tester.l10n.homeSubtitle), findsOneWidget);
      expect(find.text(tester.l10n.appName), findsNothing);
      expect(find.byType(ThemeModeToggle), findsNothing);
    });

    testWidgets('shows the name of the app instead when compact', (
      tester,
    ) async {
      await tester.pumpWidget(
        const TestMaterialApp(child: HomeHeader(compact: true)),
      );

      expect(find.text(tester.l10n.homeTitle), findsOneWidget);
      expect(find.text(tester.l10n.homeSubtitle), findsNothing);
      expect(find.text(tester.l10n.appName), findsOneWidget);
      expect(
        tester.getTopRight(find.byType(ThemeModeToggle)).dx,
        tester.getTopRight(find.byType(HomeHeader)).dx,
      );
    });
  });
}
