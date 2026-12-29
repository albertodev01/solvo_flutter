import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/graph.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template system_graph}
/// The two equations of a system as lines, which cross at the solution, with
/// dashed lines from there to the axes.
/// {@endtemplate}
class SystemGraph extends StatelessWidget {
  /// {@macro system_graph}
  const new({
    required this.plot,
    super.key,
  });

  /// What to draw to show the system.
  final SystemPlot plot;

  static const _strokeWidth = 3.0;

  /// Where a vertical line starts and ends, far outside of any view.
  static const double _farAway = 4 * GraphViewport.maxCoordinate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final SystemPlot(:lines, :solutionLabel) = plot;
    final solution = plot.solution.toOffset();
    final coloredLines = [
      (line: lines.first, color: colors.accent),
      (line: lines.last, color: colors.onSuccessContainer),
    ];

    return Stack(
      children: [
        Positioned.fill(
          child: FittedGraph(
            bounds: plot.bounds.toRect(),
            semanticsLabel: context.l10n.systemGraphLabel(
              lines.first.equation,
              lines.last.equation,
            ),
            functions: coloredLines
                .where((entry) => !entry.line.isVertical)
                .map(
                  (entry) {
                    return GraphFunction(
                      evaluator: entry.line.evaluate,
                      color: entry.color,
                      strokeWidth: _strokeWidth,
                    );
                  },
                )
                .toList(),
            guides: [
              GraphGuide(
                start: solution,
                end: Offset(solution.dx, 0),
                color: colors.textSecondary,
              ),
              GraphGuide(
                start: solution,
                end: Offset(0, solution.dy),
                color: colors.textSecondary,
              ),
              // The vertical lines, which aren't functions of x.
              ...coloredLines.where((entry) => entry.line.isVertical).map(
                (entry) {
                  final x = entry.line.position;
                  return GraphGuide(
                    start: Offset(x, -_farAway),
                    end: Offset(x, _farAway),
                    color: entry.color,
                    strokeWidth: _strokeWidth,
                    isDashed: false,
                  );
                },
              ),
            ],
            points: [
              GraphPoint(
                x: solution.dx,
                y: solution.dy,
                color: colors.textHeading,
                style: GraphPointStyle.outlined,
                label: solutionLabel,
              ),
            ],
          ),
        ),
        PositionedDirectional(
          start: SolvoSpacing.s12,
          end: SolvoSpacing.s12,
          top: SolvoSpacing.s12,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: _Legend(
              children: coloredLines.map((entry) {
                return _LegendEntry(
                  color: entry.color,
                  text: entry.line.equation,
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

/// The equations with the colors of their lines. The graph still moves when it
/// is dragged from here.
class _Legend extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // The label of the graph already has the equations.
    return ExcludeSemantics(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: SolvoBorderRadius.r12,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SolvoSpacing.s12,
              vertical: SolvoSpacing.s8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SolvoSpacing.s4,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendEntry extends StatelessWidget {
  const new({
    required this.color,
    required this.text,
  });

  static const _lineSize = Size(16, 4);

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: SolvoSpacing.s8,
      children: [
        SizedBox.fromSize(
          size: _lineSize,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: color,
              shape: const StadiumBorder(),
            ),
          ),
        ),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleSmall?.copyWith(
              color: context.colors.textHeading,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
