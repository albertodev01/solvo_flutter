import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:equations/equations.dart' show Complex;
import 'package:solvo_solvers_repository/src/common/complex_extension.dart';
import 'package:solvo_solvers_repository/src/common/plane_bounds.dart';
import 'package:solvo_solvers_repository/src/common/plane_point.dart';
import 'package:solvo_solvers_repository/src/system/linear_system.dart';
import 'package:solvo_solvers_repository/src/system/system_formatter.dart';

/// {@template plot_line}
/// An equation with two unknowns as a line of the plane, where `x₁` is on the
/// horizontal axis and `x₂` on the vertical one.
/// {@endtemplate}
class PlotLine extends Equatable {
  /// {@macro plot_line}
  const new({
    required this.horizontal,
    required this.vertical,
    required this.known,
    required this.equation,
  });

  /// The coefficient of `x₁`.
  final double horizontal;

  /// The coefficient of `x₂`.
  final double vertical;

  /// The known value of the equation.
  final double known;

  /// The equation, such as `2x₁ + x₂ = 5`.
  final String equation;

  /// Whether every point of the line has the same `x₁`, which is [position].
  bool get isVertical => vertical == 0;

  /// The value of `x₁` where the line meets the horizontal axis.
  double get position => known / horizontal;

  /// The value of `x₂` where `x₁` is [x], when the line isn't vertical.
  double evaluate(double x) => (known - horizontal * x) / vertical;

  @override
  List<Object?> get props => [horizontal, vertical, known, equation];
}

/// {@template system_plot}
/// What to draw to show a system with two unknowns and real values.
/// {@endtemplate}
class SystemPlot extends Equatable {
  /// {@macro system_plot}
  const new({
    required this.lines,
    required this.solution,
    required this.solutionLabel,
  });

  /// How much of the plane is visible around the solution, compared to its
  /// distance from the axes.
  static const _margin = 1.25;

  /// The two equations.
  final List<PlotLine> lines;

  /// The point where the [lines] cross.
  final PlanePoint solution;

  /// The values of the unknowns, such as `x₁ = 2, x₂ = 1`.
  final String solutionLabel;

  /// Creates the plot of a [system] with the given [values] of its unknowns.
  ///
  /// Returns null when the system doesn't have two unknowns and real values, or
  /// when the solution is too far from the axes.
  static SystemPlot? tryFromSystem(LinearSystem system, List<Complex> values) {
    if (system.size != 2 || !system.isReal) {
      return null;
    }

    final solution = (x: values.first.real, y: values.last.real);
    if (solution.x.abs() > maxPlotCoordinate ||
        solution.y.abs() > maxPlotCoordinate) {
      return null;
    }

    final equations = system.equations;
    final labels = values.indexed.map(
      (entry) => '${formatUnknown(entry.$1)} = ${entry.$2.format()}',
    );

    return SystemPlot(
      lines: system.coefficients.indexed.map((entry) {
        final (row, coefficients) = entry;
        return PlotLine(
          horizontal: coefficients.first.real,
          vertical: coefficients.last.real,
          known: system.knownValues[row].real,
          equation: equations[row],
        );
      }).toList(),
      solution: solution,
      solutionLabel: labels.join(', '),
    );
  }

  /// The part of the plane to show, with the solution in the middle and the
  /// axes.
  PlaneBounds get bounds {
    final PlanePoint(:x, :y) = solution;
    final distance = math.max(x.abs(), y.abs());
    final radius = math.max<double>(distance, 1) * _margin;

    return PlaneBounds(
      left: x - radius,
      right: x + radius,
      bottom: y - radius,
      top: y + radius,
    );
  }

  @override
  List<Object?> get props => [lines, solution, solutionLabel];
}
