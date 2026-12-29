import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/app/app.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/core/theme/theme.dart';

import '../../utils/test_material_app.dart';
import '../../utils/tester_extension.dart';

void main() {
  group('AppNavigationRail', () {
    testWidgets('reports the tapped destination', (tester) async {
      final selections = <AppDestination>[];
      tester.setWindowSize(tabletSize);
      await tester.pumpWidget(
        TestMaterialApp(
          child: AppNavigationRail(
            selected: AppDestination.home,
            onSelected: selections.add,
          ),
        ),
      );

      for (final destination in AppDestination.values) {
        await tester.tap(find.text(destination.shortLabel(tester.l10n)));
      }

      expect(selections, AppDestination.values);
    });

    testWidgets('marks only the destination on screen as selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      tester.setWindowSize(tabletSize);
      await tester.pumpWidget(
        TestMaterialApp(
          child: AppNavigationRail(
            selected: AppDestination.matrix,
            onSelected: (_) {},
          ),
        ),
      );

      for (final destination in AppDestination.values) {
        expect(
          tester.getSemantics(find.text(destination.shortLabel(tester.l10n))),
          isSemantics(
            isButton: true,
            isSelected: destination == AppDestination.matrix,
          ),
        );
      }

      handle.dispose();
    });

    testWidgets('keeps the theme toggle at the bottom', (tester) async {
      tester.setWindowSize(const Size(1200, 240));
      await tester.pumpWidget(
        TestMaterialApp(
          child: AppNavigationRail(
            selected: AppDestination.home,
            onSelected: (_) {},
          ),
        ),
      );
      final toggle = find.byType(ThemeModeToggle);

      expect(toggle.hitTestable(), findsOneWidget);
      expect(tester.getBottomLeft(toggle).dy, 220);
    });

    testWidgets('scrolls in a short window', (tester) async {
      tester.setWindowSize(const Size(1200, 240));
      await tester.pumpWidget(
        TestMaterialApp(
          child: AppNavigationRail(
            selected: AppDestination.home,
            onSelected: (_) {},
          ),
        ),
      );
      final last = find.text(AppDestination.integral.shortLabel(tester.l10n));

      expect(last.hitTestable(), findsNothing);

      await tester.ensureVisible(last);
      await tester.pumpAndSettle();

      expect(last.hitTestable(), findsOneWidget);
    });
  });
}
