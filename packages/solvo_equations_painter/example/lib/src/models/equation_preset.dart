import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_equations_painter_example/src/models/equation_point.dart';

double _square(double x) => x * x;
double _cube(double x) => x * x * x;
double _reciprocal(double x) => 1 / x;
double _absolute(double x) => x.abs();

/// {@template equation_preset}
/// A function the user can add to the graph, with the label that names it
/// and the notable [points] marked on its curve.
///
/// The example has no expression parser, so equations are picked from
/// [EquationPreset.all] rather than typed in.
/// {@endtemplate}
final class EquationPreset {
  /// {@macro equation_preset}
  const new({
    required this.label,
    required this.evaluator,
    this.points = const [],
  });

  /// Every equation the user can pick from, in the order the menu lists them.
  static const all = [
    EquationPreset(
      label: 'x^2',
      evaluator: _square,
      points: [
        EquationPoint(x: 0, y: 0),
        EquationPoint(
          x: 2,
          y: 4,
          label: '(2, 4)',
          style: GraphPointStyle.outlined,
        ),
      ],
    ),
    EquationPreset(
      label: 'x^3',
      evaluator: _cube,
      points: [
        _rootAtOrigin,
        EquationPoint(x: 2, y: 8, label: '(2, 8)'),
      ],
    ),
    EquationPreset(
      label: 'sin(x)',
      evaluator: math.sin,
      points: [_rootAtOrigin],
    ),
    EquationPreset(
      label: 'cos(x)',
      evaluator: math.cos,
      points: [
        EquationPoint(x: 2 * math.pi, y: 1, label: 'max (2π, 1)'),
      ],
    ),
    EquationPreset(
      label: 'tan(x)',
      evaluator: math.tan,
      points: [
        EquationPoint(
          x: math.pi,
          y: 0,
          label: 'root ≈ 3.141593',
          style: GraphPointStyle.outlined,
        ),
        EquationPoint(
          x: math.pi / 4,
          y: 1,
          label: 'tan(π/4) = 1',
        ),
      ],
    ),
    EquationPreset(
      label: 'e^x',
      evaluator: math.exp,
    ),
    EquationPreset(
      label: 'ln(x)',
      evaluator: math.log,
      points: [
        EquationPoint(
          x: 1,
          y: 0,
          label: 'x = 1',
          style: GraphPointStyle.outlined,
        ),
      ],
    ),
    EquationPreset(
      label: 'sqrt(x)',
      evaluator: math.sqrt,
    ),
    EquationPreset(
      label: '|x|',
      evaluator: _absolute,
      points: [EquationPoint(x: 0, y: 0, label: 'vertex (0, 0)')],
    ),
    EquationPreset(
      label: '1/x',
      evaluator: _reciprocal,
    ),
  ];

  static const _rootAtOrigin = EquationPoint(
    x: 0,
    y: 0,
    label: 'root x = 0',
    style: GraphPointStyle.outlined,
  );

  /// How the equation reads to the user, such as `sin(x)`.
  final String label;

  /// {@macro function_evaluator}
  final FunctionEvaluator evaluator;

  /// The notable points of the equation, such as its roots and extrema.
  final List<EquationPoint> points;
}

/// {@template plotted_equation}
/// An [EquationPreset] that is on the graph, drawn in [color].
/// {@endtemplate}
final class PlottedEquation {
  /// {@macro plotted_equation}
  const new({
    required this.preset,
    required this.color,
  });

  /// The equation being plotted.
  final EquationPreset preset;

  /// The color of the curve and of its swatch in the equations list.
  final Color color;

  /// The function the graph draws for this equation.
  GraphFunction toGraphFunction() {
    return GraphFunction(
      evaluator: preset.evaluator,
      color: color,
      strokeWidth: 3,
    );
  }

  /// The notable points of the equation, drawn in the color of its curve.
  List<GraphPoint> toGraphPoints() {
    return preset.points.map((point) => point.toGraphPoint(color)).toList();
  }
}
