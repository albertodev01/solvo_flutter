// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

import '../utils/systems.dart';

void main() {
  PlotLine buildLine() {
    return PlotLine(horizontal: 2, vertical: 1, known: 5, equation: 'e');
  }

  SystemPlot buildPlot([PlanePoint solution = (x: 2, y: 1)]) {
    return SystemPlot.tryFromSystem(
      createSystem(),
      [Complex.fromReal(solution.x), Complex.fromReal(solution.y)],
    )!;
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

      expect(plot.props, [plot.lines, (x: 2.0, y: 1.0), 'x₁ = 2, x₂ = 1']);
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

    test('needs two unknowns, real values and a close solution', () {
      const far = maxPlotCoordinate + 1;
      final values = [Complex.fromReal(1), Complex.fromReal(1)];
      final threeUnknowns = createSystem(const [
        ['1', '0', '0', '1'],
        ['0', '1', '0', '1'],
        ['0', '0', '1', '1'],
      ]);
      final complex = createSystem(const [
        ['i', '0', 'i'],
        ['0', '1', '1'],
      ]);

      expect(
        SystemPlot.tryFromSystem(threeUnknowns, [...values, values.first]),
        isNull,
      );
      expect(SystemPlot.tryFromSystem(complex, values), isNull);
      for (final (x, y) in [(far, 1.0), (1.0, -far)]) {
        expect(
          SystemPlot.tryFromSystem(
            createSystem(),
            [Complex.fromReal(x), Complex.fromReal(y)],
          ),
          isNull,
        );
      }
    });

    test('shows the solution in the middle, and the axes', () {
      const solutions = <PlanePoint>[(x: 2, y: 1), (x: -3, y: 40)];

      for (final solution in solutions) {
        final PlaneBounds(:left, :right, :bottom, :top) = buildPlot(
          solution,
        ).bounds;

        expect((left + right) / 2, solution.x);
        expect((bottom + top) / 2, solution.y);
        for (final (start, end) in [(left, right), (bottom, top)]) {
          expect(start, lessThan(0));
          expect(end, greaterThan(0));
        }
      }
    });

    test('is not empty when the solution is zero', () {
      expect(
        buildPlot((x: 0, y: 0)).bounds,
        PlaneBounds(left: -1.25, right: 1.25, bottom: -1.25, top: 1.25),
      );
    });
  });
}
