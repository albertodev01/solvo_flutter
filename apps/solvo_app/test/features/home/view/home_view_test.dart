import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/home/home.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  final fullHistory = List.generate(
    HistoryList.maxEntries,
    (index) => (
      tool: AppDestination.polynomial,
      input: 'x^3 - 2x^2 - 5x + $index = 0',
      result: '-2.0000000001, 1.0000000001, 3.0000000001',
    ),
  );

  Future<void> pumpHome(
    WidgetTester tester,
    Size size, {
    ValueChanged<AppDestination>? onToolSelected,
  }) {
    tester.setWindowSize(size);

    return tester.pumpWidget(
      TestMaterialApp(
        child: HomeView(
          history: fullHistory,
          onToolSelected: onToolSelected ?? (_) {},
        ),
      ),
    );
  }

  group('HomeView', () {
    testWidgets('reports the tool of the tapped card', (tester) async {
      final selections = <AppDestination>[];
      await pumpHome(tester, desktopSize, onToolSelected: selections.add);

      await tester.tap(find.text(tester.l10n.destinationMatrix));

      expect(selections, [AppDestination.matrix]);
    });

    testWidgets('shows the history below the tools', (tester) async {
      for (final size in [desktopSize, tabletSize, phoneSize]) {
        await pumpHome(tester, size);

        final tools = tester.getRect(find.byType(ToolGrid));
        final title = tester.getRect(find.text(tester.l10n.homeHistoryTitle));
        final history = tester.getRect(find.byType(HistoryList));

        expect(find.text(tester.l10n.homeToolsTitle), findsOneWidget);
        expect(title.top, greaterThan(tools.bottom));
        expect(history.top, greaterThan(title.bottom));
      }
    });

    testWidgets('has the theme toggle only on phones', (tester) async {
      await pumpHome(tester, tabletSize);
      expect(find.byType(ThemeModeToggle), findsNothing);

      await pumpHome(tester, phoneSize);
      expect(find.byType(ThemeModeToggle), findsOneWidget);
    });

    testWidgets('is centered when the window is larger than the content', (
      tester,
    ) async {
      const size = Size(2000, 3000);
      await pumpHome(tester, size);

      final top = tester.getRect(find.text(tester.l10n.homeToolsTitle)).top;
      final history = tester.getRect(find.byType(HistoryList));

      expect(top, greaterThan(100));
      expect(top, moreOrLessEquals(size.height - history.bottom, epsilon: 1));
      expect(history.left, greaterThan(100));
      expect(history.left, size.width - history.right);
    });

    testWidgets('scrolls to the end of the history when it does not fit', (
      tester,
    ) async {
      await pumpHome(tester, phoneSize);
      final history = find.byType(HistoryList);
      expect(tester.getRect(history).bottom, greaterThan(phoneSize.height));

      await tester.drag(find.byType(HomeView), const Offset(0, -5000));
      await tester.pumpAndSettle();

      expect(tester.getRect(history).bottom, lessThan(phoneSize.height));
    });

    testWidgets('fits on small phones with large text, in any language', (
      tester,
    ) async {
      tester.setWindowSize(const Size(320, 568));

      for (final languageCode in ['en', 'it']) {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 568),
              textScaler: TextScaler.linear(1.5),
            ),
            child: TestMaterialApp(
              locale: Locale(languageCode),
              child: HomeView(
                history: fullHistory,
                onToolSelected: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      }
    });
  });
}
