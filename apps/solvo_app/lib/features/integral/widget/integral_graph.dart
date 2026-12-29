import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template integral_graph}
/// The function with the area of its integral, and the bounds on the x axis.
///
/// A new integral moves the view to its area.
/// {@endtemplate}
class IntegralGraph extends StatelessWidget {
  /// {@macro integral_graph}
  const new({
    required this.solution,
    super.key,
  });

  /// The integral to show, or null for an empty plane.
  final IntegralSolution? solution;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = context.colors.accent;
    final integral = solution?.integral;

    return FittedGraph(
      bounds: solution?.bounds.toRect(),
      functions: [
        if (integral != null)
          GraphFunction(
            evaluator: integral.evaluator.evaluate,
            color: color,
            strokeWidth: 3,
            showArea: true,
            areaStart: math.min(integral.lower, integral.upper),
            areaEnd: math.max(integral.lower, integral.upper),
          ),
      ],
      points: [
        if (integral != null) ...[
          GraphPoint(
            x: integral.lower,
            y: 0,
            color: color,
            label: 'a = ${integral.lowerLabel}',
          ),
          GraphPoint(
            x: integral.upper,
            y: 0,
            color: color,
            label: 'b = ${integral.upperLabel}',
          ),
        ],
      ],
      semanticsLabel: integral == null
          ? l10n.plotGraphLabel(0)
          : l10n.integralGraphLabel(integral.functionLabel),
    );
  }
}
