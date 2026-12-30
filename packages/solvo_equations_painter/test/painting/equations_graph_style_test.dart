// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/painting/painting.dart';

void main() {
  const black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);

  EquationsGraphStyle build() {
    return EquationsGraphStyle(
      axisColor: black,
      gridColor: black,
      labelStyle: TextStyle(fontSize: 10),
      labelBackgroundColor: white,
      pointLabelStyle: TextStyle(fontSize: 12),
      pointLabelBackgroundColor: black,
      outlinedPointFillColor: white,
    );
  }

  group('EquationsGraphStyle', () {
    test('supports value equality', () {
      expect(build(), build());
      expect(build().copyWith(gridColor: white), isNot(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        black,
        black,
        TextStyle(fontSize: 10),
        white,
        TextStyle(fontSize: 12),
        black,
        white,
        2.0,
        1.0,
        72.0,
      ]);
    });

    test('copyWith without arguments returns an equal copy', () {
      expect(build().copyWith(), build());
    });

    test('copyWith replaces every field', () {
      final style = build().copyWith(
        axisColor: white,
        gridColor: white,
        labelStyle: TextStyle(fontSize: 12),
        labelBackgroundColor: black,
        pointLabelStyle: TextStyle(fontSize: 14),
        pointLabelBackgroundColor: white,
        outlinedPointFillColor: black,
        axisStrokeWidth: 3,
        gridStrokeWidth: 0.5,
        minGridSpacing: 40,
      );

      expect(
        style,
        EquationsGraphStyle(
          axisColor: white,
          gridColor: white,
          labelStyle: TextStyle(fontSize: 12),
          labelBackgroundColor: black,
          pointLabelStyle: TextStyle(fontSize: 14),
          pointLabelBackgroundColor: white,
          outlinedPointFillColor: black,
          axisStrokeWidth: 3,
          gridStrokeWidth: 0.5,
          minGridSpacing: 40,
        ),
      );
    });

    test('fromTheme follows the color scheme', () {
      final theme = ThemeData(brightness: Brightness.dark);
      final style = EquationsGraphStyle.fromTheme(theme);

      expect(style.axisColor, theme.colorScheme.onSurface);
      expect(style.gridColor, theme.colorScheme.outlineVariant);
      expect(style.labelStyle.color, theme.colorScheme.onSurfaceVariant);
      expect(style.labelStyle.fontSize, 10);
      expect(style.labelBackgroundColor, theme.colorScheme.surface);
      expect(
        style.pointLabelStyle.color,
        theme.colorScheme.onInverseSurface,
      );
      expect(style.pointLabelStyle.fontWeight, FontWeight.w700);
      expect(
        style.pointLabelBackgroundColor,
        theme.colorScheme.inverseSurface,
      );
      expect(style.outlinedPointFillColor, theme.colorScheme.surface);
    });

    test('asserts a positive grid spacing', () {
      expect(
        () => build().copyWith(minGridSpacing: 0),
        throwsAssertionError,
      );
    });
  });
}
