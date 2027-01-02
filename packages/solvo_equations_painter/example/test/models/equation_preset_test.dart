import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_equations_painter_example/src/models/models.dart';
import 'package:solvo_ui/solvo_ui.dart';

void main() {
  EquationPreset presetOf(String label) {
    return EquationPreset.all.firstWhere((preset) => preset.label == label);
  }

  group('EquationPreset', () {
    test('every preset has a distinct label', () {
      final labels = EquationPreset.all.map((preset) => preset.label);

      expect(labels.toSet(), hasLength(EquationPreset.all.length));
    });

    test('evaluators compute the function in their label', () {
      expect(presetOf('x^2').evaluator(3), 9);
      expect(presetOf('x^3').evaluator(-2), -8);
      expect(presetOf('sin(x)').evaluator(math.pi / 2), closeTo(1, 1e-9));
      expect(presetOf('cos(x)').evaluator(0), 1);
      expect(presetOf('tan(x)').evaluator(0), 0);
      expect(presetOf('e^x').evaluator(1), closeTo(math.e, 1e-9));
      expect(presetOf('ln(x)').evaluator(math.e), closeTo(1, 1e-9));
      expect(presetOf('sqrt(x)').evaluator(16), 4);
      expect(presetOf('|x|').evaluator(-5), 5);
      expect(presetOf('1/x').evaluator(4), 0.25);
    });

    test('every point lies on the curve of its preset', () {
      for (final preset in EquationPreset.all) {
        for (final point in preset.points) {
          expect(
            preset.evaluator(point.x),
            closeTo(point.y, 1e-9),
            reason: '${preset.label} at x = ${point.x}',
          );
        }
      }
    });

    test('only roots are drawn as rings', () {
      for (final preset in EquationPreset.all) {
        for (final point in preset.points) {
          if (point.style == GraphPointStyle.outlined) {
            expect(point.y, 0, reason: preset.label);
          }
        }
      }
    });

    test('evaluators return NaN outside their domain', () {
      expect(presetOf('ln(x)').evaluator(-1), isNaN);
      expect(presetOf('sqrt(x)').evaluator(-1), isNaN);
    });
  });

  group('PlottedEquation', () {
    const colors = SolvoColors.light();

    test('every color is different, in both themes', () {
      for (final theme in const [SolvoColors.light(), SolvoColors.dark()]) {
        final curveColors = List.generate(
          PlottedEquation.maxCount,
          (index) => PlottedEquation(
            preset: EquationPreset.all.first,
            colorIndex: index,
          ).colorOf(theme),
        );

        expect(curveColors.toSet(), hasLength(PlottedEquation.maxCount));
      }
    });

    test('toGraphFunction draws the preset in its color', () {
      final preset = presetOf('x^2');
      final function = PlottedEquation(
        preset: preset,
        colorIndex: 1,
      ).toGraphFunction(colors);

      expect(function.evaluator, preset.evaluator);
      expect(function.color, colors.primary);
      expect(function.strokeWidth, 3);
    });

    test('toGraphPoints draws the preset points in its color', () {
      final preset = presetOf('cos(x)');
      final points = PlottedEquation(
        preset: preset,
        colorIndex: 1,
      ).toGraphPoints(colors);

      expect(points, hasLength(preset.points.length));
      expect(points.map((point) => point.color), everyElement(colors.primary));
      expect(
        points.map((point) => (point.x, point.y, point.label, point.style)),
        preset.points.map(
          (point) => (point.x, point.y, point.label, point.style),
        ),
      );
    });

    test('the same preset and color give equal graph functions', () {
      final preset = presetOf('sin(x)');

      expect(
        PlottedEquation(preset: preset, colorIndex: 0).toGraphFunction(colors),
        PlottedEquation(preset: preset, colorIndex: 0).toGraphFunction(colors),
      );
    });
  });
}
