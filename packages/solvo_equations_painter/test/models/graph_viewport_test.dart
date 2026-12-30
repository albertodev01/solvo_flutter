// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_equations_painter/src/models/models.dart';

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
        GraphViewport(center: Offset(1, 2), range: 3, yScale: 2).props,
        [Offset(1, 2), 3.0, 2.0],
      );
    });

    test('copyWith without arguments returns an equal copy', () {
      expect(GraphViewport().copyWith(), GraphViewport());
    });

    test('copyWith replaces every field', () {
      expect(
        GraphViewport().copyWith(center: Offset(1, 2), range: 3, yScale: 2),
        GraphViewport(center: Offset(1, 2), range: 3, yScale: 2),
      );
    });

    test('asserts the range is within bounds', () {
      expect(() => GraphViewport(range: 0.1), throwsAssertionError);
      expect(() => GraphViewport(range: 100_000_000), throwsAssertionError);
    });

    test('asserts yScale is positive', () {
      expect(() => GraphViewport(yScale: 0), throwsAssertionError);
    });

    test('yScale stretches only the y axis', () {
      final viewport = GraphViewport(yScale: 2);

      expect(viewport.pixelsPerUnit(square), 20);
      expect(viewport.pixelsPerUnitY(square), 40);
      expect(viewport.toScreen(Offset(1, 1), square), Offset(220, 160));
      expect(
        viewport.visibleBounds(square),
        Rect.fromLTRB(-10, -5, 10, 5),
      );
    });

    test('fit fills the graph with the bounds', () {
      const bounds = Rect.fromLTRB(-3, -8, 5, 12);

      for (final size in [square, portrait, const Size(1120, 380)]) {
        final visible = GraphViewport.fit(bounds, size).visibleBounds(size);

        expect(visible.left, closeTo(bounds.left, 1e-9));
        expect(visible.top, closeTo(bounds.top, 1e-9));
        expect(visible.right, closeTo(bounds.right, 1e-9));
        expect(visible.bottom, closeTo(bounds.bottom, 1e-9));
      }
    });

    test('fit keeps the center and the height when the width is clamped', () {
      final viewport = GraphViewport.fit(
        Rect.fromLTRB(-100_000_000, -4, 300_000_000, 6),
        square,
      );
      final visible = viewport.visibleBounds(square);

      expect(viewport.range, GraphViewport.maxRange);
      expect(viewport.center, Offset(100_000_000, 1));
      expect(visible.top, closeTo(-4, 1e-9));
      expect(visible.bottom, closeTo(6, 1e-9));
    });

    test('fit only centers the view when there is nothing to fill', () {
      const bounds = Rect.fromLTRB(0, 0, 4, 2);

      expect(
        GraphViewport.fit(bounds, Size.zero),
        GraphViewport(center: Offset(2, 1)),
      );
      expect(
        GraphViewport.fit(Rect.fromLTRB(3, 1, 3, 1), square),
        GraphViewport(center: Offset(3, 1)),
      );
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

    test('panning and zooming follow the scale of each axis', () {
      final viewport = GraphViewport(yScale: 4);
      const focalPoint = Offset(50, 300);
      final zoomed = viewport.zoomAt(focalPoint, 2, square);

      expect(
        viewport.panBy(Offset(20, 40), square),
        GraphViewport(center: Offset(-1, 0.5), yScale: 4),
      );
      expect(zoomed.yScale, 4);
      expect(
        zoomed.toLogical(focalPoint, square),
        _offsetCloseTo(viewport.toLogical(focalPoint, square)),
      );
    });

    test('a squeezed y axis can be panned further', () {
      final viewport = GraphViewport(
        center: Offset(0, 500000000),
        yScale: 0.001,
      ).panBy(Offset(0, 20), square);

      expect(viewport.center.dy, closeTo(5e8 + 1000, 1e-3));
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
      expect(GraphViewport().zoomBy(1e-9).range, GraphViewport.maxRange);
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
