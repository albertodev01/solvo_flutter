import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';

// Kept at the root of test/ so golden paths resolve the same way whether the
// file runs alone or through solvo_test_optimizer's single entry point.

double _parabola(double x) => 2 * x * x - 6 * x + 1;
double _line(double x) => x - 2;
double _falling(double x) => 5 - x;
double _tan(double x) => math.tan(x);
double _steep(double x) => 100 * (x - 3);
double _cubic(double x) => x * x * x - 2 * x * x - 5 * x + 6;

void main() {
  Future<void> pumpGraph(
    WidgetTester tester,
    EquationsGraph graph, {
    ThemeData? theme,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: Scaffold(body: graph),
      ),
    );
  }

  group('EquationsGraph goldens', () {
    testWidgets('empty plane with controls', (tester) async {
      await pumpGraph(tester, const EquationsGraph());

      await expectLater(
        find.byType(EquationsGraph),
        matchesGoldenFile('golden/equations_graph_empty.png'),
      );
    });

    testWidgets('a parabola and a line', (tester) async {
      await pumpGraph(
        tester,
        const EquationsGraph(
          functions: [
            GraphFunction(evaluator: _parabola, color: Colors.blue),
            GraphFunction(evaluator: _line, color: Colors.orange),
          ],
          showZoomControls: false,
          showResetButton: false,
        ),
      );

      await expectLater(
        find.byType(EquationsGraph),
        matchesGoldenFile('golden/equations_graph_two_functions.png'),
      );
    });

    testWidgets('tan(x) breaks at its asymptotes', (tester) async {
      await pumpGraph(
        tester,
        const EquationsGraph(
          functions: [GraphFunction(evaluator: _tan, color: Colors.red)],
          showZoomControls: false,
          showResetButton: false,
        ),
      );

      await expectLater(
        find.byType(EquationsGraph),
        matchesGoldenFile('golden/equations_graph_discontinuity.png'),
      );
    });

    testWidgets('a steep line is drawn in full', (tester) async {
      await pumpGraph(
        tester,
        const EquationsGraph(
          functions: [GraphFunction(evaluator: _steep, color: Colors.purple)],
          showZoomControls: false,
          showResetButton: false,
        ),
      );

      await expectLater(
        find.byType(EquationsGraph),
        matchesGoldenFile('golden/equations_graph_steep_line.png'),
      );
    });

    testWidgets('labels stay on the edges when panned away', (tester) async {
      final controller = EquationsGraphController(
        initialViewport: const GraphViewport(center: Offset(30, -25)),
      );
      addTearDown(controller.dispose);

      await pumpGraph(
        tester,
        EquationsGraph(
          controller: controller,
          functions: const [
            GraphFunction(evaluator: _falling, color: Colors.orange),
          ],
          showZoomControls: false,
          showResetButton: false,
        ),
      );

      await expectLater(
        find.byType(EquationsGraph),
        matchesGoldenFile('golden/equations_graph_pinned_labels.png'),
      );
    });

    testWidgets('filled and outlined points with labels', (tester) async {
      await pumpGraph(
        tester,
        const EquationsGraph(
          functions: [GraphFunction(evaluator: _falling, color: Colors.orange)],
          points: [
            GraphPoint(
              x: 2,
              y: 3,
              color: Colors.orange,
              label: 'x₀ = 2',
            ),
            GraphPoint(
              x: 5,
              y: 0,
              color: Colors.orange,
              style: GraphPointStyle.outlined,
              label: 'root ≈ 5',
            ),
            GraphPoint(x: -4, y: -2, color: Colors.blue),
            GraphPoint(
              x: 0,
              y: 9.9,
              color: Colors.blue,
              label: 'Label below',
            ),
          ],
          showZoomControls: false,
          showResetButton: false,
        ),
      );

      await expectLater(
        find.byType(EquationsGraph),
        matchesGoldenFile('golden/equations_graph_points.png'),
      );
    });

    testWidgets('guides below the curve', (tester) async {
      await pumpGraph(
        tester,
        const EquationsGraph(
          functions: [GraphFunction(evaluator: _falling, color: Colors.orange)],
          points: [GraphPoint(x: 2, y: 3, color: Colors.orange)],
          guides: [
            GraphGuide(
              start: Offset(2, 3),
              end: Offset(2, 0),
              color: Colors.grey,
            ),
            GraphGuide(
              start: Offset(-1000, -1000),
              end: Offset(1000, 1000),
              color: Colors.blue,
              strokeWidth: 3,
            ),
          ],
          showZoomControls: false,
          showResetButton: false,
        ),
      );

      await expectLater(
        find.byType(EquationsGraph),
        matchesGoldenFile('golden/equations_graph_guides.png'),
      );
    });

    testWidgets('areas above and below the x axis', (tester) async {
      await pumpGraph(
        tester,
        const EquationsGraph(
          range: 4,
          functions: [
            GraphFunction(
              evaluator: math.sin,
              color: Colors.orange,
              strokeWidth: 3,
              showArea: true,
              areaStart: -math.pi / 2,
              areaEnd: math.pi,
            ),
          ],
          showZoomControls: false,
          showResetButton: false,
        ),
      );

      await expectLater(
        find.byType(EquationsGraph),
        matchesGoldenFile('golden/equations_graph_area.png'),
      );
    });

    testWidgets('a cubic with a different scale on each axis', (tester) async {
      final controller = EquationsGraphController(
        initialViewport: GraphViewport.fit(
          const Rect.fromLTRB(-3.5, -8, 4.5, 12),
          const Size(800, 600),
        ),
      );
      addTearDown(controller.dispose);

      await pumpGraph(
        tester,
        EquationsGraph(
          controller: controller,
          functions: const [
            GraphFunction(evaluator: _cubic, color: Colors.orange),
          ],
          showZoomControls: false,
          showResetButton: false,
        ),
      );

      await expectLater(
        find.byType(EquationsGraph),
        matchesGoldenFile('golden/equations_graph_fitted.png'),
      );
    });

    testWidgets('dark theme', (tester) async {
      await pumpGraph(
        tester,
        const EquationsGraph(
          functions: [
            GraphFunction(evaluator: _parabola, color: Colors.lightBlue),
          ],
        ),
        theme: ThemeData(brightness: Brightness.dark),
      );

      await expectLater(
        find.byType(EquationsGraph),
        matchesGoldenFile('golden/equations_graph_dark.png'),
      );
    });
  });
}
