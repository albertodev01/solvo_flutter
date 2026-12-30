// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_equations_painter/src/models/models.dart';

void main() {
  const blue = Color(0xFF0000FF);
  const red = Color(0xFFFF0000);

  GraphGuide createGuide() {
    return GraphGuide(start: Offset(1, 2), end: Offset(3, 4), color: blue);
  }

  group('GraphGuide', () {
    test('supports value equality', () {
      expect(createGuide(), createGuide());
      expect(createGuide(), isNot(createGuide().copyWith(color: red)));
    });

    test('props are correct', () {
      expect(createGuide().props, [
        Offset(1, 2),
        Offset(3, 4),
        blue,
        1.5,
        true,
      ]);
    });

    test('copyWith without arguments returns an equal copy', () {
      expect(createGuide().copyWith(), createGuide());
    });

    test('copyWith replaces every field', () {
      expect(
        createGuide().copyWith(
          start: Offset(5, 6),
          end: Offset(7, 8),
          color: red,
          strokeWidth: 3,
          isDashed: false,
        ),
        GraphGuide(
          start: Offset(5, 6),
          end: Offset(7, 8),
          color: red,
          strokeWidth: 3,
          isDashed: false,
        ),
      );
    });

    test('asserts a positive stroke width', () {
      expect(
        () => createGuide().copyWith(strokeWidth: 0),
        throwsAssertionError,
      );
    });
  });
}
