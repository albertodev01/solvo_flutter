import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';

/// {@template equation_point}
/// A notable point of an equation, such as a root or a maximum, marked on
/// the graph together with its curve.
/// {@endtemplate}
final class EquationPoint {
  /// {@macro equation_point}
  const new({
    required this.x,
    required this.y,
    this.label,
    this.style = GraphPointStyle.filled,
  });

  /// The logical x coordinate of the point.
  final double x;

  /// The logical y coordinate of the point.
  final double y;

  /// The text shown above the point, or nothing when null.
  final String? label;

  /// Whether the point is drawn as a solid disc or as a ring.
  final GraphPointStyle style;

  /// The point the graph draws, in the [color] of its curve.
  GraphPoint toGraphPoint(Color color) {
    return GraphPoint(
      x: x,
      y: y,
      color: color,
      label: label,
      style: style,
    );
  }
}
