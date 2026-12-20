// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_equations_painter/models/models.dart';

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
        GraphFunction(evaluator: _line, color: blue, strokeWidth: 3).props,
        [_line, blue, 3.0],
      );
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
      );

      expect(
        function,
        GraphFunction(evaluator: _parabola, color: red, strokeWidth: 4),
      );
    });

    test('asserts a positive stroke width', () {
      expect(
        () => GraphFunction(evaluator: _line, color: blue, strokeWidth: 0),
        throwsAssertionError,
      );
    });
  });
}
