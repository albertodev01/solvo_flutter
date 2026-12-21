import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';

double _square(double x) => x * x;
double _cube(double x) => x * x * x;
double _reciprocal(double x) => 1 / x;
double _absolute(double x) => x.abs();

/// {@template equation_preset}
/// A function the user can add to the graph, with the label that names it.
///
/// The example has no expression parser, so equations are picked from
/// [EquationPreset.all] rather than typed in.
/// {@endtemplate}
final class EquationPreset {
  /// {@macro equation_preset}
  const new({
    required this.label,
    required this.evaluator,
  });

  /// Every equation the user can pick from, in the order the menu lists them.
  static const all = [
    EquationPreset(label: 'x^2', evaluator: _square),
    EquationPreset(label: 'x^3', evaluator: _cube),
    EquationPreset(label: 'sin(x)', evaluator: math.sin),
    EquationPreset(label: 'cos(x)', evaluator: math.cos),
    EquationPreset(label: 'tan(x)', evaluator: math.tan),
    EquationPreset(label: 'e^x', evaluator: math.exp),
    EquationPreset(label: 'ln(x)', evaluator: math.log),
    EquationPreset(label: 'sqrt(x)', evaluator: math.sqrt),
    EquationPreset(label: '|x|', evaluator: _absolute),
    EquationPreset(label: '1/x', evaluator: _reciprocal),
  ];

  /// How the equation reads to the user, such as `sin(x)`.
  final String label;

  /// {@macro function_evaluator}
  final FunctionEvaluator evaluator;
}

/// {@template plotted_equation}
/// An [EquationPreset] that is on the graph, drawn in [color].
///
/// The color is picked when the equation is added and kept until it is
/// removed, so curves don't change color as others come and go.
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
}
