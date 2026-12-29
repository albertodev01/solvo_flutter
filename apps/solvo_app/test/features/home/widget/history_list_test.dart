import 'dart:ui';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/history.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  List<HistoryItem> createItems(int count) {
    return List.generate(
      count,
      (index) => (
        tool: AppDestination.integral,
        entry: createHistoryEntry(index),
      ),
    );
  }

  Future<void> pumpList(
    WidgetTester tester,
    List<HistoryItem> items, {
    ValueChanged<HistoryItem>? onOpened,
    Size size = desktopSize,
  }) {
    tester.setWindowSize(size);

    return tester.pumpWidget(
      TestMaterialApp(
        child: HistoryList(items: items, onOpened: onOpened ?? (_) {}),
      ),
    );
  }

  group('HistoryList', () {
    testWidgets('shows a message when there are no calculations', (
      tester,
    ) async {
      await pumpList(tester, const []);

      expect(find.text(tester.l10n.homeHistoryEmpty), findsOneWidget);
    });

    testWidgets('shows the input, the tool and the result', (tester) async {
      await pumpList(tester, const [
        (
          tool: AppDestination.nonlinear,
          entry: HistoryEntry(
            tool: 'nonlinear',
            input: 'cos(x) - x = 0',
            result: '0.739085',
          ),
        ),
      ]);

      expect(find.text('cos(x) - x = 0'), findsOneWidget);
      expect(find.text(tester.l10n.destinationNonlinear), findsOneWidget);
      expect(find.text('0.739085'), findsOneWidget);
      expect(find.text(tester.l10n.homeHistoryEmpty), findsNothing);
    });

    testWidgets('shows the calculations in the given order', (tester) async {
      final items = [2, 1].map(
        (index) => (
          tool: AppDestination.polynomial,
          entry: createHistoryEntry(index),
        ),
      );
      await pumpList(tester, items.toList());

      final [top, bottom] = items
          .map((item) => tester.getTopLeft(find.text(item.entry.input)).dy)
          .toList();
      expect(top, lessThan(bottom));
    });

    testWidgets('keeps the result on one line on phones', (
      tester,
    ) async {
      // Short, because every character of the test font is very wide.
      const result = '≈ 3.14159';
      await pumpList(tester, const [
        (
          tool: AppDestination.integral,
          entry: HistoryEntry(
            tool: 'integral',
            input: '∫ x·sin(x) dx, [0, π]',
            result: result,
          ),
        ),
      ], size: phoneSize);

      final text = tester.renderObject<RenderParagraph>(find.text(result));
      final lineHeight = text.getFullHeightForCaret(
        const TextPosition(offset: 0),
      );
      expect(text.size.height, lessThan(lineHeight * 1.5));
    });

    testWidgets('reports the calculation to open only from its button', (
      tester,
    ) async {
      final opened = <HistoryItem>[];
      final items = [AppDestination.matrix, AppDestination.integral]
          .map((tool) => (tool: tool, entry: createHistoryEntry(tool.index)))
          .toList();
      await pumpList(tester, items, onOpened: opened.add);

      await tester.tap(find.text(items.last.entry.input));
      expect(opened, isEmpty);

      final tool = tester.l10n.destinationIntegral;
      await tester.tap(
        find.byTooltip(tester.l10n.homeHistoryOpenAction(tool)),
      );
      expect(opened, [items.last]);
    });

    testWidgets('numbers the calculations from 1, with aligned texts', (
      tester,
    ) async {
      final items = createItems(HistoryRepository.maxEntries);
      await pumpList(tester, items);

      for (final (index, item) in items.indexed) {
        final number = tester.getRect(find.text('${index + 1}'));
        final input = tester.getRect(find.text(item.entry.input));

        expect(number.right, lessThan(input.left));
        expect(
          number.center.dy,
          inInclusiveRange(input.top, input.bottom + 24),
        );
      }

      // The digits of the test font are too wide for two of them to fit.
      final lefts = items
          .take(9)
          .map((item) => tester.getRect(find.text(item.entry.input)).left);
      expect(lefts.toSet(), hasLength(1));
    });

    testWidgets('has a divider only between calculations', (tester) async {
      for (final (count, dividers) in [(1, 0), (2, 1), (10, 9)]) {
        await pumpList(tester, createItems(count));

        expect(find.byType(Divider), findsNWidgets(dividers));
      }
    });

    testWidgets('highlights only the row below the mouse', (tester) async {
      Iterable<double?> opacities() => tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .map((row) => (row.decoration as BoxDecoration?)?.color?.a);

      final items = createItems(2);
      await pumpList(tester, items);
      expect(opacities(), [0, 0]);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text(items.last.entry.input)));
      await tester.pumpAndSettle();
      expect(opacities(), [0, 1]);

      await mouse.moveTo(tester.getCenter(find.text(items.first.entry.input)));
      await tester.pumpAndSettle();
      expect(opacities(), [1, 0]);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(opacities(), [0, 0]);
    });

    testWidgets('highlights without animations when they are disabled', (
      tester,
    ) async {
      Duration duration() => tester
          .widget<AnimatedContainer>(find.byType(AnimatedContainer))
          .duration;

      await pumpList(tester, createItems(1));
      expect(duration(), SolvoDurations.fast);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpAndSettle();
      expect(duration(), Duration.zero);
    });

    testWidgets('reads each row together, apart from its button', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final items = createItems(1);
      await pumpList(tester, items);

      final HistoryEntry(:input, :result) = items.single.entry;
      final tool = tester.l10n.destinationIntegral;
      expect(
        find.semantics.byLabel('1\n$input\n$tool\n$result'),
        findsOne,
      );
      semantics.dispose();
    });

    testWidgets('has the result beside the input only when there is room', (
      tester,
    ) async {
      final items = createItems(1);
      final HistoryEntry(:input, :result) = items.single.entry;

      await pumpList(tester, items);
      expect(
        tester.getRect(find.text(result)).left,
        greaterThan(tester.getRect(find.text(input)).right),
      );

      await pumpList(tester, items, size: phoneSize);
      final button = tester.getRect(find.byType(IconButton));
      final inputRect = tester.getRect(find.text(input));
      expect(
        tester.getRect(find.text(result)).top,
        greaterThanOrEqualTo(inputRect.bottom),
      );
      // The input has all the space between the number and the button.
      expect(
        button.left - inputRect.right,
        inputRect.left - tester.getRect(find.text('1')).right,
      );
    });
  });
}
