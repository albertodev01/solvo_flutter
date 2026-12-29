// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/system/system.dart';

import '../../../utils/systems.dart';

void main() {
  PlotLine buildLine() {
    return PlotLine(horizontal: 2, vertical: 1, known: 5, equation: 'e');
  }

  SystemPlot buildPlot([Offset solution = const Offset(2, 1)]) {
    return SystemPlot.fromSystem(
      createSystem(),
      solution: solution,
      solutionLabel: 'x₁ = 2, x₂ = 1',
    );
  }

  group('PlotLine', () {
    test('supports value equality', () {
      expect(buildLine(), equals(buildLine()));
    });

    test('props are correct', () {
      expect(buildLine().props, [2, 1, 5, 'e']);
    });

    test('has a height for each x', () {
      expect(buildLine().isVertical, isFalse);
      expect(buildLine().evaluate(2), 1);
    });

    test('has only a position when it is vertical', () {
      final line = PlotLine(
        horizontal: 2,
        vertical: 0,
        known: 6,
        equation: '2x₁ = 6',
      );

      expect(line.isVertical, isTrue);
      expect(line.position, 3);
    });
  });

  group('SystemPlot', () {
    test('supports value equality', () {
      expect(buildPlot(), equals(buildPlot()));
    });

    test('props are correct', () {
      final plot = buildPlot();

      expect(plot.props, [plot.lines, Offset(2, 1), 'x₁ = 2, x₂ = 1']);
    });

    test('has a line for each equation', () {
      expect(buildPlot().lines, [
        PlotLine(
          horizontal: 2,
          vertical: 1,
          known: 5,
          equation: '2x₁ + x₂ = 5',
        ),
        PlotLine(
          horizontal: 1,
          vertical: -1,
          known: 1,
          equation: 'x₁ - x₂ = 1',
        ),
      ]);
    });

    test('shows the solution in the middle, and the axes', () {
      for (final solution in const [Offset(2, 1), Offset(-3, 40)]) {
        final bounds = buildPlot(solution).bounds;

        expect(bounds.center, solution);
        expect(bounds.contains(Offset.zero), isTrue);
      }
    });

    test('is not empty when the solution is zero', () {
      expect(buildPlot(Offset.zero).bounds.width, 2.5);
    });
  });
}
