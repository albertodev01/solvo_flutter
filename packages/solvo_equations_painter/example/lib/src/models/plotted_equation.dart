import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_equations_painter_example/src/models/models.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template plotted_equation}
/// An [EquationPreset] that is on the graph, drawn in its own color.
/// {@endtemplate}
final class PlottedEquation {
  /// {@macro plotted_equation}
  const new({
    required this.preset,
    required this.colorIndex,
  });

  /// The most equations the graph can have, one for each color.
  static const maxCount = 8;

  /// The equation being plotted.
  final EquationPreset preset;

  /// The position of the color of the curve, below [maxCount].
  ///
  /// It is not a [Color], so that the curves follow the theme.
  final int colorIndex;

  /// The color of the curve and of its swatch in the equations list.
  Color colorOf(SolvoColors colors) => switch (colorIndex) {
    0 => colors.accent,
    1 => colors.primary,
    2 => colors.success,
    3 => colors.curveBlue,
    4 => colors.curvePlum,
    5 => colors.warning,
    6 => colors.onSuccessContainer,
    _ => colors.error,
  };

  /// The function the graph draws for this equation.
  GraphFunction toGraphFunction(SolvoColors colors) {
    return GraphFunction(
      evaluator: preset.evaluator,
      color: colorOf(colors),
      strokeWidth: 3,
    );
  }

  /// The notable points of the equation, drawn in the color of its curve.
  List<GraphPoint> toGraphPoints(SolvoColors colors) {
    final color = colorOf(colors);

    return preset.points.map((point) => point.toGraphPoint(color)).toList();
  }
}
