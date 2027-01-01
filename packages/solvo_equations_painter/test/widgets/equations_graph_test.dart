import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/models/models.dart';
import 'package:solvo_equations_painter/src/painting/painting.dart';
import 'package:solvo_equations_painter/src/widgets/widgets.dart';

double _line(double x) => x;
double _throws(double x) => throw StateError('nope');

const _line1 = GraphFunction(evaluator: _line, color: Colors.blue);
const _point = GraphPoint(x: 1, y: 1, color: Colors.blue, label: 'A');

void main() {
  final graphPaint = find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is GridPainter,
  );

  Future<void> pumpGraph(
    WidgetTester tester,
    Widget graph, {
    ThemeData? theme,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(body: graph),
      ),
    );
  }

  GridPainter gridPainterOf(WidgetTester tester) {
    return tester.widget<CustomPaint>(graphPaint).painter! as GridPainter;
  }

  PointsPainter pointsPainterOf(WidgetTester tester) {
    final paint = tester.widget<CustomPaint>(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint && widget.foregroundPainter is PointsPainter,
      ),
    );
    return paint.foregroundPainter! as PointsPainter;
  }

  GraphViewport viewportOf(WidgetTester tester) {
    return gridPainterOf(tester).viewport.value;
  }

  Offset localOf(WidgetTester tester, Offset global) {
    return global - tester.getTopLeft(find.byType(EquationsGraph));
  }

  group('EquationsGraph', () {
    testWidgets('shows the zoom and reset buttons by default', (tester) async {
      await pumpGraph(tester, const EquationsGraph(functions: [_line1]));

      expect(find.byTooltip('Zoom in'), findsOneWidget);
      expect(find.byTooltip('Zoom out'), findsOneWidget);
      expect(find.byTooltip('Reset view'), findsOneWidget);
    });

    testWidgets('hides the zoom buttons', (tester) async {
      await pumpGraph(tester, const EquationsGraph(showZoomControls: false));

      expect(find.byTooltip('Zoom in'), findsNothing);
      expect(find.byTooltip('Zoom out'), findsNothing);
      expect(find.byTooltip('Reset view'), findsOneWidget);
    });

    testWidgets('hides the reset button', (tester) async {
      await pumpGraph(tester, const EquationsGraph(showResetButton: false));

      expect(find.byTooltip('Zoom in'), findsOneWidget);
      expect(find.byTooltip('Reset view'), findsNothing);
    });

    testWidgets('hides every control', (tester) async {
      await pumpGraph(
        tester,
        const EquationsGraph(showZoomControls: false, showResetButton: false),
      );

      expect(find.byType(EquationsGraphControls), findsNothing);
    });

    testWidgets('starts at the given range', (tester) async {
      await pumpGraph(tester, const EquationsGraph(range: 4));

      expect(viewportOf(tester), const GraphViewport(range: 4));
    });

    testWidgets('asserts the range is within bounds', (tester) async {
      expect(() => EquationsGraph(range: 0), throwsAssertionError);
    });

    testWidgets('zoom and reset buttons change the view', (tester) async {
      await pumpGraph(tester, const EquationsGraph());

      await tester.tap(find.byTooltip('Zoom in'));
      await tester.pump();
      expect(viewportOf(tester).range, 10 / EquationsGraphController.zoomStep);

      await tester.tap(find.byTooltip('Zoom out'));
      await tester.tap(find.byTooltip('Zoom out'));
      await tester.pump();
      expect(
        viewportOf(tester).range,
        closeTo(10 * EquationsGraphController.zoomStep, 1e-9),
      );

      await tester.tap(find.byTooltip('Reset view'));
      await tester.pump();
      expect(viewportOf(tester), const GraphViewport());
    });

    group('gestures', () {
      testWidgets('dragging pans the content with the finger', (tester) async {
        // 800×600 with a range of 10 gives 30 pixels per unit.
        await pumpGraph(tester, const EquationsGraph());

        final gesture = await tester.startGesture(const Offset(400, 300));
        await gesture.moveBy(const Offset(50, 0));
        await tester.pump();
        final before = viewportOf(tester).center;

        await gesture.moveBy(const Offset(30, -60));
        await tester.pump();
        await gesture.up();

        final moved = viewportOf(tester).center - before;
        expect(moved.dx, closeTo(-1, 1e-9));
        expect(moved.dy, closeTo(-2, 1e-9));
      });

      testWidgets('pinching zooms around the fingers', (tester) async {
        await pumpGraph(tester, const EquationsGraph());

        const focalPoint = Offset(500, 350);
        final local = localOf(tester, focalPoint);
        final size = tester.getSize(find.byType(EquationsGraph));
        final anchor = viewportOf(tester).toLogical(local, size);

        final first = await tester.startGesture(
          focalPoint - const Offset(40, 0),
        );
        final second = await tester.startGesture(
          focalPoint + const Offset(40, 0),
          pointer: 2,
        );
        for (var i = 0; i < 4; i++) {
          await first.moveBy(const Offset(-20, 0));
          await second.moveBy(const Offset(20, 0));
          await tester.pump();
        }
        await first.up();
        await second.up();

        final viewport = viewportOf(tester);
        expect(viewport.range, lessThan(10));
        final after = viewport.toLogical(local, size);
        expect(after.dx, closeTo(anchor.dx, 1e-6));
        expect(after.dy, closeTo(anchor.dy, 1e-6));
      });

      testWidgets('the mouse wheel zooms around the pointer', (tester) async {
        await pumpGraph(tester, const EquationsGraph());

        const position = Offset(600, 150);
        final local = localOf(tester, position);
        final size = tester.getSize(find.byType(EquationsGraph));
        final anchor = viewportOf(tester).toLogical(local, size);
        final pointer = TestPointer(1, PointerDeviceKind.mouse);

        await tester.sendEventToBinding(pointer.hover(position));
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, -100)));
        await tester.pump();

        final zoomedIn = viewportOf(tester);
        expect(
          zoomedIn.range,
          closeTo(10 / math.pow(EquationsGraph.scrollZoomBase, 100), 1e-9),
        );
        expect(zoomedIn.toLogical(local, size).dx, closeTo(anchor.dx, 1e-9));
        expect(zoomedIn.toLogical(local, size).dy, closeTo(anchor.dy, 1e-9));

        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 200)));
        await tester.pump();

        expect(viewportOf(tester).range, greaterThan(10));
      });

      testWidgets('a trackpad pinch on the web zooms around the pointer', (
        tester,
      ) async {
        await pumpGraph(tester, const EquationsGraph());

        const position = Offset(600, 150);
        final local = localOf(tester, position);
        final size = tester.getSize(find.byType(EquationsGraph));
        final anchor = viewportOf(tester).toLogical(local, size);
        final pointer = TestPointer(1, PointerDeviceKind.mouse);

        await tester.sendEventToBinding(pointer.hover(position));
        await tester.sendEventToBinding(pointer.scale(2));
        await tester.pump();

        final zoomedIn = viewportOf(tester);
        expect(zoomedIn.range, closeTo(5, 1e-9));
        expect(zoomedIn.toLogical(local, size).dx, closeTo(anchor.dx, 1e-9));
        expect(zoomedIn.toLogical(local, size).dy, closeTo(anchor.dy, 1e-9));

        await tester.sendEventToBinding(pointer.scale(0.25));
        await tester.pump();

        expect(viewportOf(tester).range, closeTo(20, 1e-9));
      });

      testWidgets('horizontal scrolling does not zoom', (tester) async {
        await pumpGraph(tester, const EquationsGraph());
        final pointer = TestPointer(1, PointerDeviceKind.mouse);

        await tester.sendEventToBinding(pointer.hover(const Offset(400, 300)));
        await tester.sendEventToBinding(pointer.scroll(const Offset(80, 0)));
        await tester.pump();

        expect(viewportOf(tester), const GraphViewport());
      });

      testWidgets('the wheel zooms instead of scrolling a parent list', (
        tester,
      ) async {
        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);
        await pumpGraph(
          tester,
          ListView(
            controller: scrollController,
            children: const [EquationsGraph(), SizedBox(height: 2000)],
          ),
        );
        final pointer = TestPointer(1, PointerDeviceKind.mouse);

        await tester.sendEventToBinding(pointer.hover(const Offset(400, 150)));
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 100)));
        await tester.pump();

        expect(scrollController.offset, 0);
        expect(viewportOf(tester).range, greaterThan(10));

        await tester.sendEventToBinding(pointer.hover(const Offset(400, 500)));
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 100)));
        await tester.pump();

        expect(scrollController.offset, greaterThan(0));
      });
    });

    group('layout', () {
      testWidgets('falls back to a bounded size in a Column', (tester) async {
        await pumpGraph(
          tester,
          const Column(children: [EquationsGraph()]),
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(EquationsGraph)),
          const Size(800, EquationsGraph.fallbackSize),
        );
      });

      testWidgets('keeps the view when resized', (tester) async {
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await pumpGraph(tester, const EquationsGraph());

        final gesture = await tester.startGesture(const Offset(400, 300));
        await gesture.moveBy(const Offset(100, 100));
        await gesture.up();
        await tester.pump();
        final viewport = viewportOf(tester);

        await tester.binding.setSurfaceSize(const Size(400, 800));
        await tester.pump();

        expect(viewportOf(tester), viewport);
      });

      testWidgets('two graphs on one route survive navigation', (
        tester,
      ) async {
        final navigatorKey = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: navigatorKey,
            home: const Scaffold(
              body: Column(
                children: [
                  Expanded(child: EquationsGraph()),
                  Expanded(child: EquationsGraph()),
                ],
              ),
            ),
          ),
        );

        navigatorKey.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const Scaffold()),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    });

    group('controller', () {
      late EquationsGraphController controller;

      setUp(() {
        controller = EquationsGraphController();
      });

      tearDown(() {
        controller.dispose();
      });

      testWidgets('follows an external controller', (tester) async {
        await pumpGraph(tester, EquationsGraph(controller: controller));

        controller.value = const GraphViewport(center: Offset(3, 3));
        await tester.pump();
        expect(viewportOf(tester), const GraphViewport(center: Offset(3, 3)));

        await tester.tap(find.byTooltip('Zoom in'));
        expect(controller.value.range, 10 / EquationsGraphController.zoomStep);
      });

      testWidgets('does not dispose an external controller', (tester) async {
        await pumpGraph(tester, EquationsGraph(controller: controller));
        await pumpGraph(tester, const SizedBox());

        expect(controller.zoomIn, returnsNormally);
      });

      testWidgets('switches between internal and external controllers', (
        tester,
      ) async {
        final other = EquationsGraphController(
          initialViewport: const GraphViewport(range: 2),
        );
        addTearDown(other.dispose);

        await pumpGraph(tester, const EquationsGraph(range: 4));
        expect(viewportOf(tester).range, 4);

        await pumpGraph(tester, EquationsGraph(controller: controller));
        expect(viewportOf(tester), controller.value);

        await pumpGraph(tester, EquationsGraph(controller: other));
        expect(viewportOf(tester), other.value);

        await pumpGraph(tester, const EquationsGraph(range: 6));
        expect(viewportOf(tester).range, 6);
      });

      testWidgets('a new range zooms and becomes the reset target', (
        tester,
      ) async {
        await pumpGraph(tester, const EquationsGraph());
        final gesture = await tester.startGesture(const Offset(400, 300));
        await gesture.moveBy(const Offset(100, 0));
        await gesture.up();
        await tester.pump();
        final center = viewportOf(tester).center;

        await pumpGraph(tester, const EquationsGraph(range: 5));
        expect(viewportOf(tester), GraphViewport(center: center, range: 5));

        await tester.tap(find.byTooltip('Reset view'));
        await tester.pump();
        expect(viewportOf(tester), const GraphViewport(range: 5));
      });

      testWidgets('a new range leaves an external controller alone', (
        tester,
      ) async {
        await pumpGraph(tester, EquationsGraph(controller: controller));
        await pumpGraph(
          tester,
          EquationsGraph(controller: controller, range: 5),
        );

        expect(controller.value, const GraphViewport());
      });
    });

    group('efficiency', () {
      late int calls;
      late GraphFunction counted;

      setUp(() {
        calls = 0;
        counted = GraphFunction(
          evaluator: (x) {
            calls++;
            return x;
          },
          color: Colors.red,
        );
      });

      testWidgets('pressing a button does not repaint the curves', (
        tester,
      ) async {
        await pumpGraph(tester, EquationsGraph(functions: [counted]));
        calls = 0;

        final press = await tester.startGesture(
          tester.getCenter(find.byTooltip('Zoom in')),
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(calls, 0);

        await press.up();
        await tester.pump();
        expect(calls, greaterThan(0));
      });

      testWidgets('panning repaints without rebuilding', (tester) async {
        await pumpGraph(tester, EquationsGraph(functions: [counted]));
        final controls = tester.widget(find.byType(EquationsGraphControls));
        calls = 0;

        final gesture = await tester.startGesture(const Offset(400, 300));
        await gesture.moveBy(const Offset(60, 0));
        await tester.pump();
        await gesture.moveBy(const Offset(60, 0));
        await tester.pump();
        await gesture.up();

        expect(calls, greaterThan(0));
        expect(
          tester.widget(find.byType(EquationsGraphControls)),
          same(controls),
        );
      });

      testWidgets('rebuilding with equal functions does not repaint', (
        tester,
      ) async {
        late StateSetter rebuild;
        await pumpGraph(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return EquationsGraph(functions: [counted]);
            },
          ),
        );
        calls = 0;

        rebuild(() {});
        await tester.pump();

        expect(calls, 0);
      });
    });

    group('points', () {
      testWidgets('paints the given points with the graph style', (
        tester,
      ) async {
        final theme = ThemeData(brightness: Brightness.dark);
        await pumpGraph(
          tester,
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: EquationsGraph(functions: [_line1], points: [_point]),
          ),
          theme: theme,
        );
        final painter = pointsPainterOf(tester);

        expect(painter.points, [_point]);
        expect(painter.viewport, same(gridPainterOf(tester).viewport));
        expect(painter.style, gridPainterOf(tester).style);
        expect(
          painter.style.pointLabelBackgroundColor,
          theme.colorScheme.inverseSurface,
        );
        expect(painter.textScaler, const TextScaler.linear(2));
        expect(painter.labelCache, isNot(gridPainterOf(tester).labelCache));
      });

      testWidgets('paints points above the curves', (tester) async {
        await pumpGraph(
          tester,
          const EquationsGraph(functions: [_line1], points: [_point]),
        );

        final outer = tester.widget<CustomPaint>(
          find.byWidgetPredicate(
            (widget) =>
                widget is CustomPaint &&
                widget.foregroundPainter is PointsPainter,
          ),
        );
        final inner = outer.child! as CustomPaint;

        expect(inner.foregroundPainter, isA<CurvesPainter>());
      });

      testWidgets('has no points by default', (tester) async {
        await pumpGraph(tester, const EquationsGraph());

        expect(pointsPainterOf(tester).points, isEmpty);
      });
    });

    group('errors', () {
      testWidgets('reports a failing function once to the callback', (
        tester,
      ) async {
        const failing = GraphFunction(evaluator: _throws, color: Colors.red);
        final errors = <(GraphFunction, Object)>[];
        await pumpGraph(
          tester,
          EquationsGraph(
            functions: const [failing],
            onEvaluationError: (function, error, _) =>
                errors.add((function, error)),
          ),
        );
        await tester.tap(find.byTooltip('Zoom in'));
        await tester.pump();

        expect(errors, hasLength(1));
        expect(errors.single.$1, failing);
        expect(errors.single.$2, isA<StateError>());
      });

      testWidgets('reports a failing function to Flutter by default', (
        tester,
      ) async {
        await pumpGraph(
          tester,
          const EquationsGraph(
            functions: [GraphFunction(evaluator: _throws, color: Colors.red)],
          ),
        );

        expect(tester.takeException(), isA<StateError>());
      });
    });

    group('appearance', () {
      testWidgets('follows the theme by default', (tester) async {
        final theme = ThemeData(brightness: Brightness.dark);
        await pumpGraph(tester, const EquationsGraph(), theme: theme);

        expect(
          gridPainterOf(tester).style.axisColor,
          theme.colorScheme.onSurface,
        );
      });

      testWidgets('uses the given style', (tester) async {
        const style = EquationsGraphStyle(
          axisColor: Colors.red,
          gridColor: Colors.green,
          labelStyle: TextStyle(fontSize: 14),
          labelBackgroundColor: Colors.white,
          pointLabelStyle: TextStyle(fontSize: 12),
          pointLabelBackgroundColor: Colors.black,
          outlinedPointFillColor: Colors.white,
        );
        await pumpGraph(tester, const EquationsGraph(style: style));

        expect(gridPainterOf(tester).style, style);
      });

      testWidgets('scales labels with the text scale setting', (
        tester,
      ) async {
        await pumpGraph(
          tester,
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: EquationsGraph(),
          ),
        );

        expect(
          gridPainterOf(tester).textScaler,
          const TextScaler.linear(2),
        );
      });

      testWidgets('describes itself to screen readers', (tester) async {
        final semantics = tester.ensureSemantics();

        await pumpGraph(tester, const EquationsGraph(functions: [_line1]));
        expect(find.bySemanticsLabel('Graph of 1 function'), findsOneWidget);

        await pumpGraph(
          tester,
          const EquationsGraph(functions: [_line1, _line1]),
        );
        expect(find.bySemanticsLabel('Graph of 2 functions'), findsOneWidget);

        await pumpGraph(
          tester,
          const EquationsGraph(functions: [_line1], points: [_point]),
        );
        expect(
          find.bySemanticsLabel('Graph of 1 function and 1 point'),
          findsOneWidget,
        );

        await pumpGraph(
          tester,
          const EquationsGraph(points: [_point, _point]),
        );
        expect(
          find.bySemanticsLabel('Graph of 0 functions and 2 points'),
          findsOneWidget,
        );

        await pumpGraph(
          tester,
          const EquationsGraph(semanticsLabel: 'Parabola'),
        );
        expect(find.bySemanticsLabel('Parabola'), findsOneWidget);

        semantics.dispose();
      });
    });
  });
}
