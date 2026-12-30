import 'dart:ui' show Paragraph;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/models/models.dart';
import 'package:solvo_equations_painter/src/painting/painting.dart';

import '../helpers/recording_canvas.dart';

void main() {
  // 400×400 with a range of 10 gives 20 pixels per unit, origin at (200, 200).
  const size = Size(400, 400);
  const blue = Color(0xFF0000FF);
  const white = Color(0xFFFFFFFF);
  const black = Color(0xFF000000);
  const style = EquationsGraphStyle(
    axisColor: black,
    gridColor: black,
    labelStyle: TextStyle(fontSize: 10),
    labelBackgroundColor: white,
    pointLabelStyle: TextStyle(fontSize: 12),
    pointLabelBackgroundColor: black,
    outlinedPointFillColor: white,
  );
  const filled = GraphPoint(x: 2, y: 1, color: blue);
  const outlined = GraphPoint(
    x: -1,
    y: 0,
    color: blue,
    style: GraphPointStyle.outlined,
    radius: 8,
    strokeWidth: 4,
  );

  late ValueNotifier<GraphViewport> viewport;
  late AxisLabelCache labelCache;
  late RecordingCanvas canvas;

  setUp(() {
    viewport = ValueNotifier(const GraphViewport());
    labelCache = AxisLabelCache();
    canvas = RecordingCanvas();
  });

  tearDown(() {
    viewport.dispose();
    labelCache.dispose();
  });

  PointsPainter build(
    List<GraphPoint> points, {
    EquationsGraphStyle style = style,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    return PointsPainter(
      viewport: viewport,
      points: points,
      style: style,
      labelCache: labelCache,
      textScaler: textScaler,
    );
  }

  group('PointsPainter', () {
    test('draws a filled point as a solid disc', () {
      build([filled]).paint(canvas, size);

      final (center, radius, paint) = canvas.circles.single;
      expect(center, const Offset(240, 180));
      expect(radius, 6);
      expect(paint.color, blue);
      expect(paint.style, PaintingStyle.fill);
    });

    test('draws an outlined point as a ring around a hollow middle', () {
      build([outlined]).paint(canvas, size);

      expect(canvas.circles, hasLength(2));
      final (holeCenter, holeRadius, holePaint) = canvas.circles.first;
      final (ringCenter, ringRadius, ringPaint) = canvas.circles.last;

      expect(holeCenter, const Offset(180, 200));
      expect(holeRadius, 6);
      expect(holePaint.color, white);
      expect(ringCenter, holeCenter);
      expect(ringRadius, 6);
      expect(ringPaint.color, blue);
      expect(ringPaint.style, PaintingStyle.stroke);
      expect(ringPaint.strokeWidth, 4);
    });

    test('keeps a tiny ring from getting a negative radius', () {
      build([
        const GraphPoint(
          x: 0,
          y: 0,
          color: blue,
          style: GraphPointStyle.outlined,
          radius: 1,
          strokeWidth: 4,
        ),
      ]).paint(canvas, size);

      expect(canvas.circles.last.$2, 0);
    });

    test('draws no label without text', () {
      build([
        filled,
        filled.copyWith(label: ''),
      ]).paint(canvas, size);

      expect(canvas.roundedRects, isEmpty);
      expect(canvas.paragraphs, isEmpty);
    });

    test('draws the label in a rounded box centered above the point', () {
      build([filled.copyWith(label: 'A')]).paint(canvas, size);

      final (box, paint) = canvas.roundedRects.single;
      expect(paint.color, black);
      expect(box.blRadius, PointsPainter.labelRadius);
      expect(box.center.dx, closeTo(240, 1e-9));
      expect(
        box.bottom,
        closeTo(180 - filled.radius - PointsPainter.labelGap, 1e-9),
      );
      expect(
        canvas.paragraphs.single,
        Offset(box.left, box.top) + PointsPainter.labelPadding.topLeft,
      );
    });

    test('moves the label below a point near the top edge', () {
      build([const GraphPoint(x: 0, y: 9.9, color: blue, label: 'A')]).paint(
        canvas,
        size,
      );

      expect(
        canvas.roundedRects.single.$1.top,
        closeTo(2 + 6 + PointsPainter.labelGap, 1e-9),
      );
    });

    test('keeps the label inside the left and right edges', () {
      build([
        const GraphPoint(x: -10, y: 0, color: blue, label: 'A long label'),
        const GraphPoint(x: 10, y: 0, color: blue, label: 'A long label'),
      ]).paint(canvas, size);

      expect(canvas.roundedRects.first.$1.left, 0);
      expect(canvas.roundedRects.last.$1.right, closeTo(400, 1e-9));
    });

    test('draws every point before any label', () {
      final painter = build([
        filled.copyWith(label: 'A'),
        outlined.copyWith(label: 'B'),
      ]);
      final order = _OrderCanvas();

      painter.paint(order, size);

      expect(order.calls, [
        'circle',
        'circle',
        'circle',
        'rrect',
        'paragraph',
        'rrect',
        'paragraph',
      ]);
    });

    test('scales the label with the text scaler', () {
      build([filled.copyWith(label: 'A')]).paint(canvas, size);
      final plain = canvas.roundedRects.single.$1;

      build([
        filled.copyWith(label: 'A'),
      ], textScaler: const TextScaler.linear(2)).paint(canvas, size);
      final scaled = canvas.roundedRects.last.$1;

      expect(scaled.height, greaterThan(plain.height));
    });

    test('clips to the bounds of the graph', () {
      build([filled]).paint(canvas, size);

      expect(canvas.clips, [Offset.zero & size]);
      expect(canvas.saves, 1);
      expect(canvas.restores, 1);
    });

    test('skips points off screen or with non-finite coordinates', () {
      build([
        const GraphPoint(x: 20, y: 0, color: blue, label: 'A'),
        const GraphPoint(x: double.nan, y: 0, color: blue),
        const GraphPoint(x: 0, y: double.infinity, color: blue),
      ]).paint(canvas, size);

      expect(canvas.circles, isEmpty);
      expect(canvas.saves, 0);
    });

    test('draws a point that is partly on screen', () {
      build([const GraphPoint(x: 10.2, y: 0, color: blue)]).paint(
        canvas,
        size,
      );

      expect(canvas.circles, hasLength(1));
    });

    test('follows the viewport', () {
      final painter = build([filled])..paint(canvas, size);

      viewport.value = const GraphViewport(center: Offset(2, 1));
      painter.paint(canvas, size);

      expect(canvas.circles.last.$1, const Offset(200, 200));
    });

    test('reuses the paint of each point and label layouts', () {
      build([filled.copyWith(label: 'A')])
        ..paint(canvas, size)
        ..paint(canvas, size);

      expect(canvas.circles.first.$3, same(canvas.circles.last.$3));
      expect(labelCache.layoutCount, 1);
    });

    test('paints nothing without points or size', () {
      build(const []).paint(canvas, size);
      build([filled]).paint(canvas, Size.zero);

      expect(canvas.circles, isEmpty);
      expect(canvas.saves, 0);
    });

    test('repaints when the viewport changes', () {
      var repaints = 0;
      build([filled]).addListener(() => repaints++);
      viewport.value = const GraphViewport(range: 5);

      expect(repaints, 1);
    });

    test('shouldRepaint compares its inputs by value', () {
      final painter = build([filled]);

      expect(painter.shouldRepaint(build([filled])), isFalse);
      expect(painter.shouldRepaint(build([filled, outlined])), isTrue);
      expect(
        painter.shouldRepaint(
          build([filled], style: style.copyWith(outlinedPointFillColor: blue)),
        ),
        isTrue,
      );
      expect(
        painter.shouldRepaint(
          build([filled], textScaler: const TextScaler.linear(2)),
        ),
        isTrue,
      );

      final otherCache = AxisLabelCache();
      addTearDown(otherCache.dispose);
      final otherViewport = ValueNotifier(const GraphViewport());
      addTearDown(otherViewport.dispose);

      expect(
        painter.shouldRepaint(
          PointsPainter(
            viewport: viewport,
            points: const [filled],
            style: style,
            labelCache: otherCache,
          ),
        ),
        isTrue,
      );
      expect(
        painter.shouldRepaint(
          PointsPainter(
            viewport: otherViewport,
            points: const [filled],
            style: style,
            labelCache: labelCache,
          ),
        ),
        isTrue,
      );
    });
  });
}

/// Records the order of the drawing calls [PointsPainter] makes.
class _OrderCanvas extends RecordingCanvas {
  final calls = <String>[];

  @override
  void drawCircle(Offset c, double radius, Paint paint) => calls.add('circle');

  @override
  void drawRRect(RRect rrect, Paint paint) => calls.add('rrect');

  @override
  void drawParagraph(Paragraph paragraph, Offset offset) =>
      calls.add('paragraph');
}
