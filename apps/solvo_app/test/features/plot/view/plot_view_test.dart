// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/graph.dart';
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

    testWidgets('has the functions below the graph on tablets', (tester) async {
      await pumpView(tester, tabletSize);
      final card = tester.getRect(find.byType(FunctionsCard));
      final plot = tester.getRect(find.byType(PlotGraph));

      expect(plot.bottom, lessThan(card.top));
      expect(card.width, plot.width);
    });

    testWidgets('has the functions in a sheet on phones', (tester) async {
      await pumpView(tester, phoneSize);

      expect(find.byType(FunctionsSheet), findsOneWidget);
      expect(find.byType(FunctionsCard), findsNothing);
      expect(find.text(tester.l10n.destinationPlotShort), findsOneWidget);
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

    testWidgets('starts typing a new function on phones', (tester) async {
      await pumpView(tester, phoneSize);
      expect(find.text(tester.l10n.plotEmptyMessage), findsOneWidget);

      await tester.tap(find.text(tester.l10n.plotAddActionShort));
      await tester.pumpAndSettle();
      expect(find.text(tester.l10n.plotEmptyMessage), findsNothing);
      tester.testTextInput.enterText('x^2');
      await tester.pumpAndSettle();

      expect(graph(tester).functions.single.evaluator(3), 9);
    });

    testWidgets('types in the newest function on phones', (tester) async {
      await pumpView(tester, phoneSize);

      for (final text in const ['x^2', 'x + 1']) {
        await tester.tap(find.text(tester.l10n.plotAddActionShort));
        await tester.pumpAndSettle();
        tester.testTextInput.enterText(text);
        await tester.pumpAndSettle();
      }

      final functions = graph(tester).functions;
      expect(functions.map((function) => function.evaluator(3)), [9, 4]);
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
