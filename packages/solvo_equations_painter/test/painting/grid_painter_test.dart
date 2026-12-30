import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/models/models.dart';
import 'package:solvo_equations_painter/src/painting/painting.dart';

import '../helpers/recording_canvas.dart';

void main() {
  const size = Size(400, 400);
  const style = EquationsGraphStyle(
    axisColor: Color(0xFF000000),
    gridColor: Color(0xFF888888),
    labelStyle: TextStyle(fontSize: 10),
    labelBackgroundColor: Color(0xFFFFFFFF),
    pointLabelStyle: TextStyle(fontSize: 12),
    pointLabelBackgroundColor: Color(0xFF000000),
    outlinedPointFillColor: Color(0xFFFFFFFF),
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

  GridPainter build({
    EquationsGraphStyle style = style,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    return GridPainter(
      viewport: viewport,
      style: style,
      labelCache: labelCache,
      textScaler: textScaler,
    );
  }

  group('GridPainter', () {
    test('spaces the grid of each axis by its own scale', () {
      // The y axis has 2 pixels per unit, so its ticks are 50 apart.
      viewport.value = const GraphViewport(yScale: 0.1);
      build().paint(canvas, size);

      final grid = canvas.lines.where((line) => line.$3.strokeWidth == 1);
      final vertical = grid.where((line) => line.$1.dx == line.$2.dx);
      final horizontal = grid.where((line) => line.$1.dy == line.$2.dy);

      expect(vertical.map((line) => line.$1.dx), [0, 100, 300, 400]);
      expect(horizontal.map((line) => line.$1.dy), [400, 300, 100, 0]);
      expect(viewport.value.visibleBounds(size).bottom, 100);
    });

    test('paints grid lines, both axes and labels', () {
      // 20 pixels per unit and 72 pixels of spacing give a step of 5:
      // ticks at -10, -5, 0, 5 and 10 on both axes.
      build().paint(canvas, size);

      final axes = canvas.lines.where((line) => line.$3.strokeWidth == 2);
      final grid = canvas.lines.where((line) => line.$3.strokeWidth == 1);
      expect(axes, hasLength(2));
      expect(grid, hasLength(8));
      expect(canvas.paragraphs, hasLength(9));
      expect(canvas.rects, hasLength(9));
    });

    test('draws the axes through the origin', () {
      viewport.value = const GraphViewport(center: Offset(2, 1));
      build().paint(canvas, size);

      final axes = canvas.lines.where((line) => line.$3.strokeWidth == 2);
      expect(axes.first.$1, const Offset(0, 220));
      expect(axes.last.$1, const Offset(160, 0));
    });

    test('pins labels to the edges when the axes are off screen', () {
      // The origin is far to the left of the graph and far above it.
      viewport.value = const GraphViewport(center: Offset(100, -100));
      build().paint(canvas, size);

      final axes = canvas.lines.where((line) => line.$3.strokeWidth == 2);
      expect(axes, isEmpty);

      final yLabelLefts = canvas.paragraphs
          .where((offset) => offset.dx == GridPainter.labelGap)
          .toList();
      expect(yLabelLefts, isNotEmpty);

      final xLabelTops = canvas.paragraphs
          .where((offset) => offset.dy == GridPainter.labelGap)
          .toList();
      expect(xLabelTops, isNotEmpty);
    });

    test('reuses laid-out labels between frames', () {
      final painter = build()..paint(canvas, size);
      final layouts = labelCache.layoutCount;
      painter.paint(RecordingCanvas(), size);

      expect(labelCache.layoutCount, layouts);
    });

    test('paints nothing on an empty size', () {
      build().paint(canvas, Size.zero);

      expect(canvas.lines, isEmpty);
      expect(canvas.paragraphs, isEmpty);
    });

    test('repaints when the viewport changes', () {
      var repaints = 0;
      build().addListener(() => repaints++);
      viewport.value = const GraphViewport(range: 5);

      expect(repaints, 1);
    });

    test('shouldRepaint compares every field', () {
      final painter = build();

      expect(painter.shouldRepaint(build()), isFalse);
      expect(
        painter.shouldRepaint(build(style: style.copyWith(gridStrokeWidth: 3))),
        isTrue,
      );
      expect(
        painter.shouldRepaint(build(textScaler: const TextScaler.linear(2))),
        isTrue,
      );
      expect(
        painter.shouldRepaint(
          GridPainter(
            viewport: ValueNotifier(const GraphViewport()),
            style: style,
            labelCache: labelCache,
          ),
        ),
        isTrue,
      );
      expect(
        painter.shouldRepaint(
          GridPainter(
            viewport: viewport,
            style: style,
            labelCache: AxisLabelCache(),
          ),
        ),
        isTrue,
      );
    });
  });
}
