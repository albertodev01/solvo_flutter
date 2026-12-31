import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/graph.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';

import '../../utils/test_material_app.dart';
import '../../utils/tester_extension.dart';

void main() {
  const bounds = Rect.fromLTRB(0, -1, 4, 2);

  Future<void> pumpGraph(
    WidgetTester tester, {
    Rect? bounds = bounds,
    Size size = const Size(600, 400),
    double minWidthFraction = 0.25,
    bool hasSameScales = true,
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: Center(
          child: SizedBox.fromSize(
            size: size,
            child: FittedGraph(
              bounds: bounds,
              semanticsLabel: 'graph',
              functions: const [
                GraphFunction(evaluator: math.sin, color: Colors.red),
              ],
              points: const [GraphPoint(x: 1, y: 2, color: Colors.red)],
              guides: const [
                GraphGuide(
                  start: Offset.zero,
                  end: Offset(1, 2),
                  color: Colors.red,
                ),
              ],
              minWidthFraction: minWidthFraction,
              hasSameScales: hasSameScales,
            ),
          ),
        ),
      ),
    );
  }

  EquationsGraph graph(WidgetTester tester) {
    return tester.widget(find.byType(EquationsGraph));
  }

  GraphViewport viewport(WidgetTester tester) {
    return graph(tester).controller!.value;
  }

  Rect visible(WidgetTester tester) {
    return viewport(
      tester,
    ).visibleBounds(tester.getSize(find.byType(EquationsGraph)));
  }

  group('FittedGraph', () {
    testWidgets('has a framed graph with the given content', (tester) async {
      await pumpGraph(tester);

      expect(find.byType(GraphFrame), findsOneWidget);
      expect(graph(tester).functions, hasLength(1));
      expect(graph(tester).points, hasLength(1));
      expect(graph(tester).guides, hasLength(1));
      expect(find.bySemanticsLabel('graph'), findsOneWidget);
      expect(find.byTooltip(tester.l10n.graphResetAction), findsOneWidget);
    });

    testWidgets('shows the whole bounds', (tester) async {
      await pumpGraph(tester);

      expect(visible(tester).left, lessThan(0));
      expect(visible(tester).right, greaterThan(4));
      expect(visible(tester).top, lessThan(-1));
      expect(visible(tester).bottom, greaterThan(2));
    });

    testWidgets('has the default view without bounds', (tester) async {
      await pumpGraph(tester, bounds: null);

      expect(viewport(tester), const GraphViewport());
    });

    testWidgets('stays where it is when the bounds are removed', (
      tester,
    ) async {
      await pumpGraph(tester);
      final before = viewport(tester);

      await pumpGraph(tester, bounds: null);
      expect(viewport(tester), before);
    });

    testWidgets('keeps the view of the user until the bounds change', (
      tester,
    ) async {
      await pumpGraph(tester);
      graph(tester).controller!.zoomIn();
      final moved = viewport(tester);

      await pumpGraph(tester, size: const Size(500, 400));
      expect(viewport(tester), moved);

      await pumpGraph(tester, bounds: const Rect.fromLTRB(5, 0, 6, 1));
      expect(viewport(tester), isNot(moved));
    });

    testWidgets('shows less of very tall bounds when they must be wider', (
      tester,
    ) async {
      const tall = Rect.fromLTRB(0, 0, 4, 40);

      await pumpGraph(tester, bounds: tall);
      final narrow = visible(tester);
      await pumpGraph(
        tester,
        bounds: tall.translate(1, 0),
        minWidthFraction: 0.01,
      );

      expect(narrow.top, lessThan(0));
      expect(narrow.bottom, lessThan(40));
      expect(visible(tester).bottom, greaterThan(40));
    });

    testWidgets('fills the graph with the bounds when the scales can differ', (
      tester,
    ) async {
      const tall = Rect.fromLTRB(0, -10, 4, 400);

      await pumpGraph(tester, bounds: tall, hasSameScales: false);

      expect(visible(tester).left, closeTo(tall.left, 1e-6));
      expect(visible(tester).right, closeTo(tall.right, 1e-6));
      expect(visible(tester).top, closeTo(tall.top, 1e-6));
      expect(visible(tester).bottom, closeTo(tall.bottom, 1e-6));
    });

    testWidgets('keeps its view when a lazy list scrolls away from it', (
      tester,
    ) async {
      await tester.pumpWidget(
        TestMaterialApp(
          child: ListView.builder(
            itemCount: 10,
            itemBuilder: (context, index) => SizedBox(
              height: 500,
              child: index == 0
                  ? const FittedGraph(bounds: bounds, semanticsLabel: 'graph')
                  : null,
            ),
          ),
        ),
      );
      final controller = graph(tester).controller!..zoomIn();
      final moved = controller.value;
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;

      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      expect(find.byType(EquationsGraph), findsNothing);

      position.jumpTo(0);
      await tester.pump();
      expect(viewport(tester), moved);
    });
  });
}
