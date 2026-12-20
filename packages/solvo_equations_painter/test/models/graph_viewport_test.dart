// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_equations_painter/models/models.dart';

Matcher _offsetCloseTo(Offset expected) {
  return isA<Offset>()
      .having((o) => o.dx, 'dx', closeTo(expected.dx, 1e-9))
      .having((o) => o.dy, 'dy', closeTo(expected.dy, 1e-9));
}

void main() {
  const square = Size(400, 400);
  const portrait = Size(400, 800);

  group('GraphViewport', () {
    test('defaults to the origin with a range of 10', () {
      expect(GraphViewport().center, Offset.zero);
      expect(GraphViewport().range, 10);
    });

    test('supports value equality', () {
      expect(GraphViewport(), GraphViewport());
      expect(GraphViewport(range: 5), isNot(GraphViewport()));
    });

    test('props are correct', () {
      expect(
        GraphViewport(center: Offset(1, 2), range: 3).props,
        [Offset(1, 2), 3.0],
      );
    });

    test('copyWith without arguments returns an equal copy', () {
      expect(GraphViewport().copyWith(), GraphViewport());
    });

    test('copyWith replaces every field', () {
      expect(
        GraphViewport().copyWith(center: Offset(1, 2), range: 3),
        GraphViewport(center: Offset(1, 2), range: 3),
      );
    });

    test('asserts the range is within bounds', () {
      expect(() => GraphViewport(range: 0.1), throwsAssertionError);
      expect(() => GraphViewport(range: 1000), throwsAssertionError);
    });

    test('uses the shorter side for one shared scale', () {
      expect(GraphViewport().pixelsPerUnit(square), 20);
      expect(GraphViewport().pixelsPerUnit(portrait), 20);
      expect(GraphViewport().pixelsPerUnit(Size.zero), 0);
    });

    test('maps the center to the middle of the graph', () {
      final viewport = GraphViewport(center: Offset(3, -2));

      expect(viewport.toScreen(Offset(3, -2), square), Offset(200, 200));
      expect(viewport.toLogical(Offset(200, 200), square), Offset(3, -2));
    });

    test('y grows upwards on screen', () {
      expect(GraphViewport().toScreen(Offset(1, 1), square), Offset(220, 180));
    });

    test('toScreen and toLogical are inverses', () {
      final viewport = GraphViewport(center: Offset(1.5, -7), range: 3);
      const point = Offset(-0.25, 12.5);

      expect(
        viewport.toLogical(viewport.toScreen(point, portrait), portrait),
        _offsetCloseTo(point),
      );
    });

    test('toLogical returns the center for an empty size', () {
      final viewport = GraphViewport(center: Offset(4, 5));

      expect(viewport.toLogical(Offset(10, 10), Size.zero), Offset(4, 5));
    });

    test('visibleBounds keeps the scale equal on both axes', () {
      expect(
        GraphViewport().visibleBounds(portrait),
        Rect.fromLTRB(-10, -20, 10, 20),
      );
    });

    test('panBy moves the content with the drag', () {
      final viewport = GraphViewport().panBy(Offset(20, 40), square);

      expect(viewport.center, Offset(-1, 2));
    });

    test('panBy ignores an empty size', () {
      expect(GraphViewport().panBy(Offset(20, 40), Size.zero), GraphViewport());
    });

    test('panBy stops at maxCoordinate', () {
      final viewport = GraphViewport().panBy(
        Offset(-1000000000000, 1000000000000),
        square,
      );

      expect(
        viewport.center,
        Offset(GraphViewport.maxCoordinate, GraphViewport.maxCoordinate),
      );
    });

    test('panBy recovers from a NaN delta', () {
      final viewport = GraphViewport(
        center: Offset(1, 1),
      ).panBy(Offset(double.nan, double.nan), square);

      expect(viewport.center, Offset.zero);
    });

    test('zoomBy divides the range and clamps it', () {
      expect(GraphViewport().zoomBy(2).range, 5);
      expect(GraphViewport().zoomBy(0.5).range, 20);
      expect(GraphViewport().zoomBy(1000).range, GraphViewport.minRange);
      expect(GraphViewport().zoomBy(0.001).range, GraphViewport.maxRange);
      expect(GraphViewport().zoomBy(0).range, GraphViewport.maxRange);
      expect(GraphViewport().zoomBy(double.nan).range, 10);
    });

    test('zoomAt keeps the point under the focal point fixed', () {
      final viewport = GraphViewport(center: Offset(2, 3), range: 7);
      const focalPoint = Offset(50, 300);
      final anchor = viewport.toLogical(focalPoint, portrait);

      for (final factor in [1.5, 0.25, 1000.0]) {
        final zoomed = viewport.zoomAt(focalPoint, factor, portrait);

        expect(
          zoomed.toLogical(focalPoint, portrait),
          _offsetCloseTo(anchor),
        );
      }
    });

    test('zoomAt zooms around the center for an empty size', () {
      expect(
        GraphViewport().zoomAt(Offset(10, 10), 2, Size.zero),
        GraphViewport(range: 5),
      );
    });
  });
}
