import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  const size = Size(700, 700);

  Future<List<(Offset, double)>> pumpGraph(
    WidgetTester tester, {
    List<PlotFunction> functions = const [],
    PlotTrace? trace,
    bool compact = false,
    double bottomInset = 0,
  }) async {
    final taps = <(Offset, double)>[];
    tester.setWindowSize(size);
    await tester.pumpWidget(
      TestMaterialApp(
        child: PlotGraph(
          functions: functions,
          trace: trace,
          compact: compact,
          bottomInset: bottomInset,
          onTap: (position, tolerance) => taps.add((position, tolerance)),
        ),
      ),
    );

    return taps;
  }

  EquationsGraph graph(WidgetTester tester) {
    return tester.widget(find.byType(EquationsGraph));
  }

  group('PlotGraph', () {
    testWidgets('draws only visible and valid functions', (tester) async {
      await pumpGraph(
        tester,
        functions: [
          PlotFunction(id: 0, text: 'x', colorIndex: 0),
          PlotFunction(id: 1, text: 'x', colorIndex: 1, isVisible: false),
          PlotFunction(id: 2, text: 'foo(', colorIndex: 2),
          PlotFunction(id: 3, text: '2x', colorIndex: 3),
        ],
      );
      final functions = graph(tester).functions;

      expect(functions.map((function) => function.evaluator(1)), [1, 2]);
      expect(
        find.bySemanticsLabel(tester.l10n.plotGraphLabel(2)),
        findsOneWidget,
      );
    });

    testWidgets('draws equal curves after a rebuild', (tester) async {
      final functions = [PlotFunction(id: 0, text: 'x', colorIndex: 0)];
      await pumpGraph(tester, functions: functions);
      final before = graph(tester).functions;
      await pumpGraph(tester, functions: functions);

      expect(graph(tester).functions, before);
    });

    testWidgets('marks the traced point', (tester) async {
      const trace = PlotTrace(
        functionId: 0,
        colorIndex: 0,
        position: Offset(1, 2),
      );
      await pumpGraph(tester);
      expect(graph(tester).points, isEmpty);

      await pumpGraph(tester, trace: trace);
      final point = graph(tester).points.single;

      expect(point.position, trace.position);
      expect(point.label, trace.label);
    });

    testWidgets('reports taps in the units of the plane', (tester) async {
      final taps = await pumpGraph(tester);

      // The graph is 14 units wide, which is 50 pixels for each one.
      await tester.tapAt(const Offset(400, 250));

      final (position, tolerance) = taps.single;
      expect(position, const Offset(1, 2));
      expect(tolerance, PlotGraph.tapTolerance / 50);
    });

    testWidgets('does not report drags or taps on the buttons', (tester) async {
      final taps = await pumpGraph(tester);

      await tester.dragFrom(const Offset(350, 350), const Offset(100, 0));
      await tester.tap(find.byTooltip(tester.l10n.graphZoomInAction));
      await tester.pump();

      expect(taps, isEmpty);
    });

    testWidgets('zooms and resets with the buttons', (tester) async {
      await pumpGraph(tester);
      final controller = graph(tester).controller!;
      expect(controller.value.range, 7);

      await tester.tap(find.byTooltip(tester.l10n.graphZoomOutAction));
      expect(controller.value.range, greaterThan(7));

      await tester.tap(find.byTooltip(tester.l10n.graphResetAction));
      expect(controller.value.range, 7);
    });

    testWidgets('has a closer view on phones', (tester) async {
      await pumpGraph(tester, compact: true);

      expect(graph(tester).controller?.value.range, 3.6);
    });

    testWidgets('keeps the buttons above the bottom inset', (tester) async {
      await pumpGraph(tester, bottomInset: 100);

      expect(
        tester.getBottomLeft(find.byType(EquationsGraphControls)).dy,
        size.height - 100,
      );
    });

    test('has a different color for each index', () {
      const themes = [SolvoColors.light(), SolvoColors.dark()];

      for (final colors in themes) {
        final palette = List.generate(
          PlotFunction.colorCount,
          (index) => PlotGraph.colorOf(colors, index),
        );
        expect(palette.toSet(), hasLength(PlotFunction.colorCount));
      }
    });
  });
}
