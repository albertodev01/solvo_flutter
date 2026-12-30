// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_equations_painter/src/models/models.dart';

double _line(double x) => x;
double _parabola(double x) => x * x;

void main() {
  const blue = Color(0xFF0000FF);
  const red = Color(0xFFFF0000);

  group('GraphFunction', () {
    test('supports value equality', () {
      expect(
        GraphFunction(evaluator: _line, color: blue),
        GraphFunction(evaluator: _line, color: blue),
      );
      expect(
        GraphFunction(evaluator: _line, color: blue),
        isNot(GraphFunction(evaluator: _parabola, color: blue)),
      );
    });

    test('props are correct', () {
      expect(
        GraphFunction(
          evaluator: _line,
          color: blue,
          strokeWidth: 3,
          showArea: true,
          areaStart: 1,
          areaEnd: 2,
        ).props,
        [_line, blue, 3.0, true, 1.0, 2.0],
      );
    });

    test('has no area by default, and no limits when it has one', () {
      final function = GraphFunction(evaluator: _line, color: blue);

      expect(function.showArea, isFalse);
      expect(function.areaStart, double.negativeInfinity);
      expect(function.areaEnd, double.infinity);
    });

    test('defaults to a stroke width of 2', () {
      expect(GraphFunction(evaluator: _line, color: blue).strokeWidth, 2);
    });

    test('copyWith without arguments returns an equal copy', () {
      final function = GraphFunction(evaluator: _line, color: blue);

      expect(function.copyWith(), function);
    });

    test('copyWith replaces every field', () {
      final function = GraphFunction(evaluator: _line, color: blue).copyWith(
        evaluator: _parabola,
        color: red,
        strokeWidth: 4,
        showArea: true,
        areaStart: 1,
        areaEnd: 2,
      );

      expect(
        function,
        GraphFunction(
          evaluator: _parabola,
          color: red,
          strokeWidth: 4,
          showArea: true,
          areaStart: 1,
          areaEnd: 2,
        ),
      );
    });

    test('asserts a positive stroke width', () {
      expect(
        () => GraphFunction(evaluator: _line, color: blue, strokeWidth: 0),
        throwsAssertionError,
      );
    });

    test('asserts that the area does not end before it starts', () {
      expect(
        () => GraphFunction(
          evaluator: _line,
          color: blue,
          areaStart: 2,
          areaEnd: 1,
        ),
        throwsAssertionError,
      );
    });
  });
}
