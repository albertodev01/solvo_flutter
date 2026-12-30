import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/models/models.dart';
import 'package:solvo_equations_painter/src/painting/painting.dart';
import 'package:solvo_equations_painter/src/sampling/sampling.dart';

import '../helpers/recording_canvas.dart';

double _line(double x) => x;
double _tan(double x) => math.tan(x);
double _undefined(double x) => double.nan;
double _throws(double x) => throw StateError('nope');

void main() {
  const size = Size(400, 400);
  const line = GraphFunction(evaluator: _line, color: Color(0xFF0000FF));
  const tan = GraphFunction(
    evaluator: _tan,
    color: Color(0xFFFF0000),
    strokeWidth: 3,
  );
  const failing = GraphFunction(evaluator: _throws, color: Color(0xFF000000));

  late ValueNotifier<GraphViewport> viewport;
  late RecordingCanvas canvas;

  setUp(() {
    viewport = ValueNotifier(const GraphViewport());
    canvas = RecordingCanvas();
  });

  tearDown(() {
    viewport.dispose();
  });

  CurvesPainter build(
    List<GraphFunction> functions, {
    FunctionSampler sampler = const FunctionSampler(),
    GraphFunctionErrorCallback? onError,
  }) {
    return CurvesPainter(
      viewport: viewport,
      functions: functions,
      sampler: sampler,
      onError: onError,
    );
  }

  group('CurvesPainter', () {
    test('draws one path per function with its color and width', () {
      build([line, tan]).paint(canvas, size);

      expect(canvas.paths, hasLength(2));
      expect(canvas.paths.first.$2.color, line.color);
      expect(canvas.paths.first.$2.strokeWidth, 2);
      expect(canvas.paths.last.$2.color, tan.color);
      expect(canvas.paths.last.$2.strokeWidth, 3);
      expect(canvas.paths.last.$2.style, PaintingStyle.stroke);
    });

    test('draws the whole visible line', () {
      build([line]).paint(canvas, size);

      expect(
        pathLength(canvas.paths.single.$1),
        closeTo(400 * math.sqrt2, 1e-3),
      );
    });

    test('fills the areas below every curve', () {
      const area = GraphFunction(
        evaluator: _line,
        color: Color(0xFF00FF00),
        showArea: true,
        areaStart: 0,
        areaEnd: 5,
      );
      build([line, area]).paint(canvas, size);
      final [(path, paint), (_, first), (_, second)] = canvas.paths;

      expect(path.getBounds(), const Rect.fromLTRB(200, 100, 300, 200));
      expect(paint.style, PaintingStyle.fill);
      expect(paint.color.a, closeTo(CurvesPainter.areaOpacity, 1e-6));
      expect(paint.color.withValues(alpha: 1), area.color);
      expect(first.color, line.color);
      expect(second.color, area.color);
    });

    test('does not fill an area that is not visible', () {
      build([
        line.copyWith(showArea: true, areaStart: 50, areaEnd: 60),
      ]).paint(canvas, size);

      expect(canvas.paths.single.$2.style, PaintingStyle.stroke);
    });

    test('reports a failing function with an area only once', () {
      final errors = <Object>[];
      build(
        [failing.copyWith(showArea: true)],
        onError: (_, error, _) => errors.add(error),
      ).paint(canvas, size);

      expect(errors, hasLength(1));
      expect(canvas.paths, isEmpty);
    });

    test('clips to the bounds of the graph', () {
      build([line]).paint(canvas, size);

      expect(canvas.clips, [Offset.zero & size]);
      expect(canvas.saves, 1);
      expect(canvas.restores, 1);
    });

    test('follows the viewport', () {
      final painter = build([line])..paint(canvas, size);
      final before = canvas.paths.single.$1.getBounds();

      viewport.value = const GraphViewport(center: Offset(0, 5));
      painter.paint(canvas, size);

      expect(canvas.paths.last.$1.getBounds(), isNot(before));
    });

    test('reuses the paint of each function between frames', () {
      final painter = build([line])
        ..paint(canvas, size)
        ..paint(canvas, size);

      expect(painter, isNotNull);
      expect(canvas.paths.first.$2, same(canvas.paths.last.$2));
    });

    test('skips functions with nothing to draw', () {
      build([
        const GraphFunction(evaluator: _undefined, color: Color(0xFF000000)),
      ]).paint(canvas, size);

      expect(canvas.paths, isEmpty);
    });

    test('paints nothing without functions or size', () {
      build(const []).paint(canvas, size);
      build([line]).paint(canvas, Size.zero);

      expect(canvas.paths, isEmpty);
      expect(canvas.saves, 0);
    });

    test('reports each failing function once to onError', () {
      final errors = <(GraphFunction, Object)>[];
      build(
          [failing, line],
          onError: (function, error, _) => errors.add((function, error)),
        )
        ..paint(canvas, size)
        ..paint(canvas, size);

      expect(errors, hasLength(1));
      expect(errors.single.$1, failing);
      expect(errors.single.$2, isA<StateError>());
      expect(canvas.paths, hasLength(2));
    });

    test('reports through FlutterError without onError', () {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);

      build([failing])
        ..paint(canvas, size)
        ..paint(canvas, size);

      expect(reported, hasLength(1));
      expect(reported.single.exception, isA<StateError>());
      expect(reported.single.library, 'solvo_equations_painter');
    });

    test('repaints when the viewport changes', () {
      var repaints = 0;
      build([line]).addListener(() => repaints++);
      viewport.value = const GraphViewport(range: 5);

      expect(repaints, 1);
    });

    test('shouldRepaint compares functions by value', () {
      final painter = build([line]);

      expect(painter.shouldRepaint(build([line])), isFalse);
      expect(painter.shouldRepaint(build([line, tan])), isTrue);
      expect(
        painter.shouldRepaint(
          build([line], sampler: const FunctionSampler(samplesPerPixel: 2)),
        ),
        isTrue,
      );
      expect(
        painter.shouldRepaint(
          CurvesPainter(
            viewport: ValueNotifier(const GraphViewport()),
            functions: [line],
          ),
        ),
        isTrue,
      );
    });
  });
}
