import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/app_localizations_extension.dart';
import 'package:solvo_app/core/graph/graph_frame.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';

/// The space on each side of the bounds, in logical pixels, where the buttons
/// don't cover the labels of the points.
const _sideInset = 80.0;

/// How much taller than the bounds the view is.
const _heightMargin = 1.4;

/// {@template fitted_graph}
/// A framed graph that starts from the part of the plane in [bounds], whatever
/// its size is.
///
/// New bounds move the view. When the size changes, the same part is shown
/// again unless the user has moved the view. A lazy list doesn't dispose it
/// when it is far from the screen, because it would forget that view.
/// {@endtemplate}
class FittedGraph extends StatefulWidget {
  /// {@macro fitted_graph}
  const new({
    required this.bounds,
    required this.semanticsLabel,
    this.functions = const [],
    this.points = const [],
    this.guides = const [],
    this.minWidthFraction = 0.25,
    this.hasSameScales = true,
    super.key,
  });

  /// The part of the plane to show, whose `top` is the smallest y value.
  ///
  /// When null, the view stays where it is.
  final Rect? bounds;

  /// What screen readers announce for the graph.
  final String semanticsLabel;

  /// The functions to plot.
  final List<GraphFunction> functions;

  /// The points to mark.
  final List<GraphPoint> points;

  /// The dashed lines to draw.
  final List<GraphGuide> guides;

  /// The smallest part of the width that [bounds] can take.
  ///
  /// When both axes have the same scale, very tall bounds would be too narrow
  /// to read. In that case only the part near the x axis is visible.
  final double minWidthFraction;

  /// Whether one unit is equally long on both axes.
  ///
  /// When false, [bounds] fill the graph, whatever their proportions are.
  final bool hasSameScales;

  @override
  State<FittedGraph> createState() => _FittedGraphState();
}

class _FittedGraphState extends State<FittedGraph>
    with AutomaticKeepAliveClientMixin {
  final _controller = EquationsGraphController();

  /// The bounds that the view was last moved to.
  Rect? _shown;

  void _fit(Rect bounds, Size size) {
    final isNew = bounds != _shown;
    final wasMoved = _controller.value != _controller.initialViewport;
    _shown = bounds;

    _controller.initialViewport = widget.hasSameScales
        ? _viewportFor(bounds, size, widget.minWidthFraction)
        : GraphViewport.fit(bounds, size);
    if (isNew || !wasMoved) {
      _controller.reset();
    }
  }

  /// The view of a graph of [size] that shows [bounds], in at least
  /// [minWidthFraction] of the width.
  GraphViewport _viewportFor(Rect bounds, Size size, double minWidthFraction) {
    if (size.isEmpty) {
      return const GraphViewport();
    }

    // Bounds without a width or a height still need some space.
    final width = math.max(bounds.width, 1);
    final height = math.max(bounds.height, 1) * _heightMargin;
    final usableWidth = math.max(size.width - 2 * _sideInset, size.width / 2);
    final widthScale = usableWidth / width;
    final scale = math.max(
      math.min(widthScale, size.height / height),
      widthScale * minWidthFraction,
    );

    final range = (size.shortestSide / (2 * scale)).clamp(
      GraphViewport.minRange,
      GraphViewport.maxRange,
    );
    final visibleHeight = size.height * 2 * range / size.shortestSide;
    final isAbove = bounds.bottom >= -bounds.top;
    final centerY = height <= visibleHeight
        ? bounds.center.dy
        : visibleHeight * (isAbove ? 0.3 : -0.3);

    return GraphViewport(
      center: Offset(bounds.center.dx, centerY),
      range: range,
    );
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return GraphFrame(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bounds = widget.bounds;
          // The size is only known here, and waiting for the next frame would
          // show the wrong view for one. Moving the controller during a build
          // is safe because only painters listen to it: a listener that
          // rebuilds a widget would throw.
          if (bounds != null) {
            _fit(bounds, constraints.biggest);
          }

          return EquationsGraph(
            controller: _controller,
            functions: widget.functions,
            points: widget.points,
            guides: widget.guides,
            tooltips: context.l10n.graphTooltips,
            semanticsLabel: widget.semanticsLabel,
          );
        },
      ),
    );
  }
}
