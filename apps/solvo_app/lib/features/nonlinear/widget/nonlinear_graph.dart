import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/graph.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template nonlinear_graph}
/// The function with its root, where the method started, and dashed lines that
/// show how it moved from each guess to the next.
/// {@endtemplate}
class NonlinearGraph extends StatelessWidget {
  /// {@macro nonlinear_graph}
  const new({
    required this.solution,
    super.key,
  });

  /// The solution to show, or null for an empty plane.
  final NonlinearSolution? solution;

  /// The path of the method: from each guess on the x axis to the curve and,
  /// for the methods that follow straight lines, from there to the next guess.
  Iterable<(Offset, Offset)> _segmentsOf(NonlinearSolution solution) {
    final NonlinearSolution(:equation, :startPoints, :guesses) = solution;
    final method = equation.method;

    final toCurve = guesses.map(
      (guess) => (Offset(guess.x, 0), Offset(guess.x, guess.y)),
    );
    if (!method.followsLines || solution.steps == 0) {
      return toCurve;
    }

    // Two starting points and the guess that follows are on the same line.
    final isSecant = method.hasTwoStarts && !method.needsInterval;
    final path = guesses.skip(isSecant ? startPoints.length : 0).toList();
    final firstLine = [
      ...startPoints.map((point) => point.toOffset()),
      Offset(path.first.x, 0),
    ]..sort((a, b) => a.dx.compareTo(b.dx));

    return [
      ...toCurve,
      if (method.hasTwoStarts) (firstLine.first, firstLine.last),
      ...path.indexed.skip(1).map((entry) {
        final (index, guess) = entry;
        final previous = path[index - 1];
        return (Offset(previous.x, previous.y), Offset(guess.x, 0));
      }),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final solution = this.solution;

    if (solution == null) {
      return FittedGraph(
        bounds: null,
        semanticsLabel: l10n.plotGraphLabel(0),
      );
    }

    final NonlinearSolution(:equation, :root) = solution;
    return FittedGraph(
      bounds: solution.bounds.toRect(),
      functions: [
        GraphFunction(
          evaluator: equation.evaluator.evaluate,
          color: colors.accent,
          strokeWidth: 3,
        ),
      ],
      points: [
        ...solution.startPoints.indexed.map((entry) {
          final (index, point) = entry;
          return GraphPoint(
            x: point.x,
            y: point.y,
            color: colors.accent,
            label: equation.namedStarts[index],
          );
        }),
        if (root != null)
          GraphPoint(
            x: root,
            y: 0,
            color: colors.accent,
            style: GraphPointStyle.outlined,
            label: l10n.nonlinearGraphRoot(solution.shortRootText),
          ),
      ],
      guides: _segmentsOf(solution).map(
        (segment) {
          final (start, end) = segment;
          return GraphGuide(
            start: start,
            end: end,
            color: colors.textSecondary,
          );
        },
      ).toList(),
      minWidthFraction: 0.1,
      semanticsLabel: l10n.nonlinearGraphLabel(
        equation.functionLabel,
      ),
    );
  }
}
