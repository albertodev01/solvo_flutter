import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:solvo_solvers_repository/common/plane_bounds.dart';
import 'package:solvo_solvers_repository/common/plane_point.dart';
import 'package:solvo_solvers_repository/system/linear_system.dart';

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

  /// Creates the plot of a [system] with two unknowns and the given
  /// [solution].
  factory fromSystem(
    LinearSystem system, {
    required PlanePoint solution,
    required String solutionLabel,
  }) {
    final equations = system.equations;

    return SystemPlot(
      lines: system.coefficients.indexed.map((entry) {
        final (row, values) = entry;
        return PlotLine(
          horizontal: values.first.real,
          vertical: values.last.real,
          known: system.knownValues[row].real,
          equation: equations[row],
        );
      }).toList(),
      solution: solution,
      solutionLabel: solutionLabel,
    );
  }

  /// How much of the plane is visible around the solution, compared to its
  /// distance from the axes.
  static const _margin = 1.25;

  /// The two equations.
  final List<PlotLine> lines;

  /// The point where the [lines] cross.
  final PlanePoint solution;

  /// The values of the unknowns, such as `x₁ = 2, x₂ = 1`.
  final String solutionLabel;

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
