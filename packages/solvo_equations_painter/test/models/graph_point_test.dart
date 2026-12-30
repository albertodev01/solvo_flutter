// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_equations_painter/src/models/models.dart';

void main() {
  const blue = Color(0xFF0000FF);
  const red = Color(0xFFFF0000);

  group('GraphPoint', () {
    test('supports value equality', () {
      expect(
        GraphPoint(x: 1, y: 2, color: blue, label: 'A'),
        GraphPoint(x: 1, y: 2, color: blue, label: 'A'),
      );
      expect(
        GraphPoint(x: 1, y: 2, color: blue),
        isNot(GraphPoint(x: 1, y: 2, color: blue, label: 'A')),
      );
    });

    test('props are correct', () {
      expect(
        GraphPoint(
          x: 1,
          y: 2,
          color: blue,
          label: 'A',
          style: GraphPointStyle.outlined,
          radius: 8,
          strokeWidth: 3,
        ).props,
        [1.0, 2.0, blue, 'A', GraphPointStyle.outlined, 8.0, 3.0],
      );
    });

    test('defaults to a filled point without a label', () {
      final point = GraphPoint(x: 1, y: 2, color: blue);

      expect(point.label, isNull);
      expect(point.style, GraphPointStyle.filled);
      expect(point.radius, 6);
      expect(point.strokeWidth, 2.5);
    });

    test('position combines both coordinates', () {
      expect(GraphPoint(x: 1, y: 2, color: blue).position, Offset(1, 2));
    });

    test('copyWith without arguments returns an equal copy', () {
      final point = GraphPoint(x: 1, y: 2, color: blue, label: 'A');

      expect(point.copyWith(), point);
    });

    test('copyWith replaces every field', () {
      final point = GraphPoint(x: 1, y: 2, color: blue).copyWith(
        x: 3,
        y: 4,
        color: red,
        label: 'B',
        style: GraphPointStyle.outlined,
        radius: 8,
        strokeWidth: 3,
      );

      expect(
        point,
        GraphPoint(
          x: 3,
          y: 4,
          color: red,
          label: 'B',
          style: GraphPointStyle.outlined,
          radius: 8,
          strokeWidth: 3,
        ),
      );
    });

    test('asserts a positive radius and stroke width', () {
      expect(
        () => GraphPoint(x: 0, y: 0, color: blue, radius: 0),
        throwsAssertionError,
      );
      expect(
        () => GraphPoint(x: 0, y: 0, color: blue, strokeWidth: 0),
        throwsAssertionError,
      );
    });
  });
}
