// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/graph.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpView(WidgetTester tester, Size size) {
    tester.setWindowSize(size);

    return tester.pumpWidget(
      TestMaterialApp(
        child: PlotView(),
      ),
    );
  }

  Future<void> addFunction(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField).last, text);
    await tester.pump();
    await tester.tap(find.text(tester.l10n.plotAddAction));
    await tester.pumpAndSettle();
  }

  /// Opens the functions on phones.
  Future<void> openPanel(WidgetTester tester) async {
    await tester.tap(find.byType(FunctionsButton));
    await tester.pumpAndSettle();
  }

  Future<void> closePanel(WidgetTester tester) async {
    await tester.tap(find.text(tester.l10n.plotDoneAction));
    await tester.pumpAndSettle();
  }

  /// Types in the function that has the focus, or in a new one when the last
  /// isn't empty.
  Future<void> typeFunction(WidgetTester tester, String text) async {
    final last = tester.widget<TextField>(find.byType(TextField).last);
    if (last.controller?.text.isNotEmpty ?? false) {
      await tester.tap(find.text(tester.l10n.plotAddActionShort));
      await tester.pumpAndSettle();
    }
    tester.testTextInput.enterText(text);
    await tester.pumpAndSettle();
  }

  EquationsGraph graph(WidgetTester tester) {
    return tester.widget(find.byType(EquationsGraph));
  }

  group('PlotView', () {
    testWidgets('has the functions beside the graph on desktops', (
      tester,
    ) async {
      await pumpView(tester, desktopSize);
      final card = tester.getRect(find.byType(FunctionsCard));
      final plot = tester.getRect(find.byType(PlotGraph));

      expect(find.text(tester.l10n.plotTitle), findsOneWidget);
      expect(card.right, lessThan(plot.left));
      expect(card.height, plot.height);
    });

    testWidgets('gives the graph all the space of a large window', (
      tester,
    ) async {
      const size = Size(2560, 1440);
      await pumpView(tester, desktopSize);
      final cardWidth = tester.getSize(find.byType(FunctionsCard)).width;

      await pumpView(tester, size);
      final card = tester.getRect(find.byType(FunctionsCard));
      final frame = tester.getRect(find.byType(GraphFrame));

      expect(card.left, 24);
      expect(card.width, cardWidth);
      expect(frame.right, size.width - 24);
      expect(frame.bottom, size.height - 24);
    });

    for (final (name, size) in [
      ('phones', phoneSize),
      ('tablets', tabletSize),
    ]) {
      testWidgets('has the functions in a panel over the graph on $name', (
        tester,
      ) async {
        await pumpView(tester, size);
        expect(tester.getSize(find.byType(PlotGraph)), size);
        expect(find.byType(FunctionsPanel), findsNothing);
        expect(find.byType(FunctionsCard), findsNothing);
        expect(find.text(tester.l10n.destinationPlotShort), findsOneWidget);

        await openPanel(tester);
        await typeFunction(tester, 'x^2');
        await typeFunction(tester, 'x');
        await closePanel(tester);

        expect(graph(tester).functions, hasLength(2));
        expect(find.text(tester.l10n.plotFunctionsAction(2)), findsOneWidget);
      });
    }

    testWidgets('has the panel over the bottom bar on phones', (tester) async {
      tester.setWindowSize(phoneSize);
      await tester.pumpSolvoApp(location: plotPagePath);

      await openPanel(tester);

      final panel = tester.getRect(find.byType(FunctionsPanel));
      expect(panel.bottom, phoneSize.height);
      expect(panel.width, phoneSize.width);
    });

    testWidgets('has the panel in the middle of the graph on tablets, above '
        'the keyboard', (tester) async {
      const keyboardHeight = 300.0;
      // Narrow enough for the panel to reach the navigation rail.
      const size = Size(700, 1000);
      tester.setWindowSize(size);
      await tester.pumpSolvoApp(location: plotPagePath);
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboardHeight);

      await openPanel(tester);
      for (var i = 0; i < PlotFunction.maxCount; i++) {
        await typeFunction(tester, 'x + $i');
      }

      final panel = tester.getRect(find.byType(FunctionsPanel));
      final page = tester.getRect(find.byType(PlotGraph));
      final field = tester.getRect(find.byType(TextField).last);
      const freeHeight = 1000 - keyboardHeight;
      expect(panel.center.dx, page.center.dx);
      expect(panel.left, greaterThanOrEqualTo(page.left));
      expect(panel.bottom, freeHeight);
      expect(
        panel.height,
        moreOrLessEquals(freeHeight * FunctionsPanel.maxHeightFraction),
      );
      expect(field.bottom, lessThanOrEqualTo(freeHeight));
    });

    testWidgets('shows a larger part of the plane on tablets', (tester) async {
      await pumpView(tester, phoneSize);
      final phoneRange = graph(tester).controller!.value.range;
      await tester.pumpWidget(const SizedBox.shrink());

      await pumpView(tester, tabletSize);

      expect(graph(tester).controller!.value.range, greaterThan(phoneRange));
    });

    testWidgets('keeps the button between those of the graph on small phones', (
      tester,
    ) async {
      await pumpView(tester, const Size(320, 568));
      await openPanel(tester);
      for (var i = 0; i < PlotFunction.maxCount; i++) {
        await typeFunction(tester, 'x + $i');
      }
      await closePanel(tester);

      final button = tester.getRect(find.byType(FunctionsButton));
      final reset = find.byTooltip(tester.l10n.graphResetAction);
      final zoom = find.byTooltip(tester.l10n.graphZoomOutAction);
      expect(
        find.text(tester.l10n.plotFunctionsAction(PlotFunction.maxCount)),
        findsOneWidget,
      );
      expect(button.left, greaterThan(tester.getRect(reset).right));
      expect(button.right, lessThan(tester.getRect(zoom).left));
    });

    testWidgets('does not overflow in a short window', (tester) async {
      await pumpView(tester, const Size(700, 320));

      expect(tester.takeException(), isNull);
    });

    testWidgets('adds, edits, hides and removes functions', (tester) async {
      await pumpView(tester, desktopSize);
      expect(graph(tester).functions, isEmpty);

      await addFunction(tester, 'sin(x)');
      await addFunction(tester, 'e^x');
      expect(graph(tester).functions, hasLength(2));

      await tester.enterText(find.byType(TextField).at(1), 'x + 5');
      await tester.pumpAndSettle();
      expect(graph(tester).functions.last.evaluator(1), 6);

      await tester.tap(find.byTooltip(tester.l10n.plotHideAction(1)));
      await tester.pumpAndSettle();
      expect(graph(tester).functions, hasLength(1));

      await tester.tap(find.byTooltip(tester.l10n.plotRemoveAction(2)));
      await tester.pumpAndSettle();
      expect(graph(tester).functions, isEmpty);
      expect(find.byType(FunctionField), findsOneWidget);
    });

    testWidgets('starts typing the first function on phones', (tester) async {
      await pumpView(tester, phoneSize);

      await openPanel(tester);
      tester.testTextInput.enterText('x^2');
      await tester.pumpAndSettle();

      // The curve is on the graph before the panel closes.
      expect(graph(tester).functions.single.evaluator(3), 9);
      await closePanel(tester);
      expect(find.byType(FunctionsPanel), findsNothing);
      expect(graph(tester).functions, hasLength(1));
    });

    testWidgets('types in the newest function on phones', (tester) async {
      await pumpView(tester, phoneSize);
      await openPanel(tester);

      await typeFunction(tester, 'x^2');
      await typeFunction(tester, 'x + 1');

      final functions = graph(tester).functions;
      expect(functions.map((function) => function.evaluator(3)), [9, 4]);
    });

    testWidgets('edits the functions when the panel opens again', (
      tester,
    ) async {
      await pumpView(tester, phoneSize);
      await openPanel(tester);
      await typeFunction(tester, 'x^2');
      await closePanel(tester);

      await openPanel(tester);
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.tap(find.byTooltip(tester.l10n.plotHideAction(1)));
      await tester.pumpAndSettle();
      expect(graph(tester).functions, isEmpty);

      await tester.tap(find.byTooltip(tester.l10n.plotRemoveAction(1)));
      await tester.pumpAndSettle();
      expect(find.text(tester.l10n.plotEmptyMessage), findsOneWidget);
      await closePanel(tester);
      expect(find.text(tester.l10n.plotAddAction), findsOneWidget);
    });

    testWidgets('removes the functions left empty after the panel closes', (
      tester,
    ) async {
      await pumpView(tester, phoneSize);
      await openPanel(tester);
      final height = tester.getSize(find.byType(FunctionsPanel)).height;

      await tester.tap(find.text(tester.l10n.plotDoneAction));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getSize(find.byType(FunctionsPanel)).height, height);

      await tester.pumpAndSettle();
      expect(find.text(tester.l10n.plotAddAction), findsOneWidget);
    });

    testWidgets('closes the panel with a tap on the graph or the back button', (
      tester,
    ) async {
      await pumpView(tester, phoneSize);

      await openPanel(tester);
      await tester.tapAt(const Offset(200, 100));
      await tester.pumpAndSettle();
      expect(find.byType(FunctionsPanel), findsNothing);

      await openPanel(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(FunctionsPanel), findsNothing);
    });

    testWidgets('shows the function being typed above the keyboard', (
      tester,
    ) async {
      const keyboardHeight = 336.0;
      await pumpView(tester, phoneSize);
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboardHeight);
      await openPanel(tester);

      for (var i = 0; i < PlotFunction.maxCount; i++) {
        await typeFunction(tester, 'x + $i');
      }

      final panel = tester.getRect(find.byType(FunctionsPanel));
      final done = tester.getRect(find.text(tester.l10n.plotDoneAction));
      final field = tester.getRect(find.byType(TextField).last);
      final keyboardTop = phoneSize.height - keyboardHeight;
      expect(tester.takeException(), isNull);
      expect(panel.top, greaterThan(200));
      expect(field.top, greaterThan(done.bottom));
      expect(field.bottom, lessThanOrEqualTo(keyboardTop));
    });

    testWidgets('has no room for more functions than colors on desktops', (
      tester,
    ) async {
      await pumpView(tester, desktopSize);
      final message = find.text(
        tester.l10n.plotLimitMessage(PlotFunction.maxCount),
      );

      for (var i = 0; i < PlotFunction.maxCount; i++) {
        expect(message, findsNothing);
        await addFunction(tester, 'x + $i');
      }
      expect(message, findsOneWidget);
      expect(find.byType(FunctionAdder), findsNothing);

      await tester.tap(find.byTooltip(tester.l10n.plotRemoveAction(1)));
      await tester.pumpAndSettle();
      expect(message, findsNothing);
      expect(find.byType(FunctionAdder), findsOneWidget);
    });

    testWidgets('has no room for more functions than colors on phones', (
      tester,
    ) async {
      await pumpView(tester, phoneSize);
      await openPanel(tester);
      for (var i = 0; i < PlotFunction.maxCount; i++) {
        await typeFunction(tester, 'x + $i');
      }

      await tester.tap(find.text(tester.l10n.plotAddActionShort));
      await tester.pumpAndSettle();

      expect(graph(tester).functions, hasLength(PlotFunction.maxCount));
      expect(
        find.text(tester.l10n.plotLimitMessage(PlotFunction.maxCount)),
        findsOneWidget,
      );
    });

    testWidgets('traces the tapped curve', (tester) async {
      await pumpView(tester, desktopSize);
      await addFunction(tester, 'sin(x)');

      final list = tester.widget(find.byType(FunctionList));

      await tester.tapAt(tester.getCenter(find.byType(PlotGraph)));
      await tester.pumpAndSettle();

      expect(graph(tester).points.single.label, '(0 ; 0)');
      // The functions are still the same, so their list isn't built again.
      expect(tester.widget(find.byType(FunctionList)), same(list));
    });
  });
}
