import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/models/models.dart';
import 'package:solvo_equations_painter/src/painting/painting.dart';

import '../helpers/recording_canvas.dart';

void main() {
  // With the default range of 10, a unit takes 10 pixels.
  const size = Size(200, 200);
  late ValueNotifier<GraphViewport> viewport;

  setUp(() => viewport = ValueNotifier(const GraphViewport()));

  tearDown(() => viewport.dispose());

  RecordingCanvas paintGuides(List<GraphGuide> guides, {Size size = size}) {
    final canvas = RecordingCanvas();
    GuidesPainter(viewport: viewport, guides: guides).paint(canvas, size);
    return canvas;
  }

  GraphGuide guide(Offset start, Offset end) {
    return GraphGuide(start: start, end: end, color: Colors.grey);
  }

  group('GuidesPainter', () {
    test('draws dashes from the start to the end', () {
      final canvas = paintGuides([guide(Offset.zero, const Offset(2.3, 0))]);
      final (path, paint) = canvas.paths.single;

      // The dashes start after 0, 10 and 20 pixels, and the last one is cut.
      expect(path.computeMetrics(), hasLength(3));
      expect(pathLength(path), closeTo(5 + 5 + 3, 1e-3));
      expect(path.getBounds().left, closeTo(100, 1e-3));
      expect(path.getBounds().right, closeTo(123, 1e-3));
      expect(paint.color, isSameColorAs(Colors.grey));
      expect(paint.strokeWidth, 1.5);
      expect(canvas.clips, [Offset.zero & size]);
      expect((canvas.saves, canvas.restores), (1, 1));
    });

    test('has dashes of the same length at every zoom level', () {
      final guides = [guide(Offset.zero, const Offset(2, 0))];
      viewport.value = const GraphViewport(range: 5);

      final (path, _) = paintGuides(guides).paths.single;
      expect(path.computeMetrics().first.length, closeTo(5, 1e-3));
      expect(path.computeMetrics(), hasLength(4));
    });

    test('only draws the visible dashes of a very long guide', () {
      for (final direction in const [
        Offset(1, 0),
        Offset(0, 1),
        Offset(-1, 1),
      ]) {
        final canvas = paintGuides([
          guide(direction * -1e6, direction * 1e6),
        ]);

        final (path, _) = canvas.paths.single;
        expect(path.computeMetrics().length, inInclusiveRange(20, 30));
      }
    });

    test('draws the visible part of a solid guide as one line', () {
      final canvas = paintGuides([
        guide(
          const Offset(2, -1000000),
          const Offset(2, 1000000),
        ).copyWith(isDashed: false),
      ]);

      final (path, _) = canvas.paths.single;
      expect(path.computeMetrics(), hasLength(1));
      expect(path.getBounds().left, closeTo(120, 1e-3));
      // The line continues for its own width outside the graph.
      expect(path.getBounds().height, closeTo(203, 1e-3));
    });

    test('skips the guides that are not visible', () {
      final canvas = paintGuides([
        guide(const Offset(20, 0), const Offset(30, 0)),
        guide(const Offset(20, -5), const Offset(20, 5)),
        guide(const Offset(-5, 20), const Offset(5, 20)),
        guide(const Offset(0, 25), const Offset(25, 0)),
      ]);

      expect(canvas.paths, isEmpty);
    });

    test('skips the guides without a length or that are not finite', () {
      final canvas = paintGuides([
        guide(Offset.zero, Offset.zero),
        guide(Offset.zero, const Offset(double.nan, 0)),
        guide(Offset.zero, const Offset(0, double.infinity)),
      ]);

      expect(canvas.paths, isEmpty);
    });

    test('draws nothing without guides or space', () {
      expect(paintGuides(const []).saves, 0);
      expect(
        paintGuides(
          [guide(Offset.zero, const Offset(1, 0))],
          size: Size.zero,
        ).saves,
        0,
      );
    });

    test('repaints only when something changed', () {
      final guides = [guide(Offset.zero, const Offset(1, 0))];
      final painter = GuidesPainter(viewport: viewport, guides: guides);
      final other = ValueNotifier(const GraphViewport());
      addTearDown(other.dispose);

      expect(
        painter.shouldRepaint(
          GuidesPainter(viewport: viewport, guides: [...guides]),
        ),
        isFalse,
      );
      expect(
        painter.shouldRepaint(
          GuidesPainter(viewport: viewport, guides: const []),
        ),
        isTrue,
      );
      expect(
        painter.shouldRepaint(GuidesPainter(viewport: other, guides: guides)),
        isTrue,
      );
    });
  });
}
