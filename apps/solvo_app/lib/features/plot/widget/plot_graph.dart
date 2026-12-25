import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// Called when the user taps the point of the plane at [position].
///
/// The size of a finger is [tolerance], in the units of the plane.
typedef PlotTapCallback = void Function(Offset position, double tolerance);

/// {@template plot_graph}
/// The curves of the plot, with the point the user is reading.
/// {@endtemplate}
class PlotGraph extends StatefulWidget {
  /// {@macro plot_graph}
  const new({
    required this.functions,
    required this.trace,
    required this.compact,
    required this.onTap,
    this.bottomInset = 0,
    super.key,
  });

  /// The functions of the plot, including those without a curve.
  final List<PlotFunction> functions;

  /// {@macro plot_trace}
  final PlotTrace? trace;

  /// Whether the page is on a phone, where the graph shows a smaller part of
  /// the plane.
  final bool compact;

  /// {@macro plot_tapped}
  final PlotTapCallback onTap;

  /// The height covered by another widget at the bottom, where the buttons
  /// must not be.
  final double bottomInset;

  /// How far from a curve, in logical pixels, a tap still finds it.
  static const tapTolerance = 32.0;

  static const _range = 7.0;
  static const _compactRange = 3.6;
  static const _curveWidth = 3.0;

  /// The color for [PlotFunction.colorIndex].
  static Color colorOf(SolvoColors colors, int index) => switch (index) {
    0 => colors.accent,
    1 => colors.primary,
    2 => colors.success,
    3 => colors.warning,
    4 => colors.error,
    _ => colors.onSuccessContainer,
  };

  @override
  State<PlotGraph> createState() => _PlotGraphState();
}

class _PlotGraphState extends State<PlotGraph> {
  late final _controller = EquationsGraphController(
    initialViewport: GraphViewport(
      range: widget.compact ? PlotGraph._compactRange : PlotGraph._range,
    ),
  );

  void _handleTap(Offset position, Size size) {
    final viewport = _controller.value;

    widget.onTap(
      viewport.toLogical(position, size),
      PlotGraph.tapTolerance / viewport.pixelsPerUnit(size),
    );
  }

  List<GraphFunction> _curves(SolvoColors colors) {
    final curves = <GraphFunction>[];
    for (final function in widget.functions) {
      final evaluator = function.evaluator;
      if (function.isVisible && evaluator != null) {
        curves.add(
          GraphFunction(
            evaluator: evaluator.evaluate,
            color: PlotGraph.colorOf(colors, function.colorIndex),
            strokeWidth: PlotGraph._curveWidth,
          ),
        );
      }
    }

    return curves;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final curves = _curves(colors);
    final trace = widget.trace;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;

        return Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              excludeFromSemantics: true,
              onTapUp: (details) => _handleTap(details.localPosition, size),
              child: EquationsGraph(
                controller: _controller,
                functions: curves,
                points: [
                  if (trace != null)
                    GraphPoint(
                      x: trace.position.dx,
                      y: trace.position.dy,
                      color: PlotGraph.colorOf(colors, trace.colorIndex),
                      style: GraphPointStyle.outlined,
                      label: trace.label,
                    ),
                ],
                showZoomControls: false,
                showResetButton: false,
                semanticsLabel: l10n.plotGraphLabel(curves.length),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: widget.bottomInset,
              child: EquationsGraphControls(
                onZoomIn: _controller.zoomIn,
                onZoomOut: _controller.zoomOut,
                onReset: _controller.reset,
                tooltips: EquationsGraphTooltips(
                  reset: l10n.graphResetAction,
                  zoomIn: l10n.graphZoomInAction,
                  zoomOut: l10n.graphZoomOutAction,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
