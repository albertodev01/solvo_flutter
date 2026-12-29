import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/graph.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template polynomial_graph}
/// The curve of a polynomial with its real roots.
///
/// Each axis has its own scale, because polynomials are often much taller than
/// the distance between their roots.
/// {@endtemplate}
class PolynomialGraph extends StatelessWidget {
  /// {@macro polynomial_graph}
  const new({
    required this.equation,
    required this.plot,
    super.key,
  });

  /// The equation, for screen readers.
  final String equation;

  /// What to draw to show the polynomial.
  ///
  /// When null, the plane is empty.
  final PolynomialPlot? plot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = context.colors.accent;
    final plot = this.plot;

    if (plot == null) {
      return FittedGraph(
        bounds: null,
        semanticsLabel: l10n.plotGraphLabel(0),
      );
    }

    return FittedGraph(
      bounds: plot.bounds.toRect(),
      hasSameScales: false,
      semanticsLabel: l10n.polynomialGraphLabel(equation),
      functions: [
        GraphFunction(evaluator: plot.evaluate, color: color, strokeWidth: 3),
      ],
      points: plot.roots.map((root) {
        return GraphPoint(
          x: root.value.real,
          y: 0,
          color: color,
          style: GraphPointStyle.outlined,
          label: root.shortText,
        );
      }).toList(),
    );
  }
}
