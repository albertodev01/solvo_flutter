import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/core/theme/theme.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

import '../../../utils/history.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpHome(
    WidgetTester tester,
    Size size, {
    ValueChanged<AppDestination>? onToolSelected,
    ValueChanged<HistoryItem>? onHistoryItemOpened,
    HistoryRepository? historyRepository,
  }) async {
    tester.setWindowSize(size);

    await tester.pumpWidget(
      TestMaterialApp(
        historyRepository: historyRepository ?? await createHistory(),
        child: HomeView(
          onToolSelected: onToolSelected ?? (_) {},
          onHistoryItemOpened: onHistoryItemOpened ?? (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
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

    testWidgets('shows new calculations as soon as they are made', (
      tester,
    ) async {
      final historyRepository = await createHistory(count: 0);
      await pumpHome(
        tester,
        desktopSize,
        historyRepository: historyRepository,
      );
      expect(find.text(tester.l10n.homeHistoryEmpty), findsOneWidget);
      expect(find.byType(ClearHistoryButton), findsNothing);

      final entry = createHistoryEntry(1);
      await historyRepository.add(entry);
      await tester.pumpAndSettle();

      expect(find.text(entry.input), findsOneWidget);
      expect(find.text(entry.result), findsOneWidget);
      expect(find.byType(ClearHistoryButton), findsOneWidget);
    });

    testWidgets('builds the new calculations only once it is visible', (
      tester,
    ) async {
      final historyRepository = await createHistory(count: 1);
      Future<void> pumpVisibility({required bool isVisible}) async {
        await tester.pumpWidget(
          TestMaterialApp(
            historyRepository: historyRepository,
            child: TickerMode(
              enabled: isVisible,
              child: HomeView(
                onToolSelected: (_) {},
                onHistoryItemOpened: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      tester.setWindowSize(desktopSize);
      await pumpVisibility(isVisible: true);
      await pumpVisibility(isVisible: false);
      final list = tester.widget(find.byType(HistoryList));

      final entry = createHistoryEntry(1);
      await historyRepository.add(entry);
      await tester.pumpAndSettle();
      expect(tester.widget(find.byType(HistoryList)), same(list));

      await pumpVisibility(isVisible: true);
      expect(find.text(entry.input), findsOneWidget);
    });

    testWidgets('reports the calculation to open', (tester) async {
      final opened = <HistoryItem>[];
      await pumpHome(
        tester,
        desktopSize,
        historyRepository: await createHistory(count: 1),
        onHistoryItemOpened: opened.add,
      );

      final button = find.byIcon(Icons.arrow_forward_rounded);
      await tester.ensureVisible(button);
      await tester.tap(button);

      expect(opened, [
        (tool: AppDestination.polynomial, entry: createHistoryEntry(0)),
      ]);
    });

    testWidgets('clears the history after a confirmation', (tester) async {
      final historyRepository = await createHistory();
      await pumpHome(tester, phoneSize, historyRepository: historyRepository);

      await tester.ensureVisible(find.byType(ClearHistoryButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ClearHistoryButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(tester.l10n.homeHistoryClearConfirm));
      await tester.pumpAndSettle();

      expect(historyRepository.entries, isEmpty);
      expect(find.text(tester.l10n.homeHistoryEmpty), findsOneWidget);
      expect(find.byType(ClearHistoryButton), findsNothing);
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
      expect(history.width, LimitedWidth.maxWidth);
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
              historyRepository: await createHistory(),
              child: HomeView(
                onToolSelected: (_) {},
                onHistoryItemOpened: (_) {},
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
