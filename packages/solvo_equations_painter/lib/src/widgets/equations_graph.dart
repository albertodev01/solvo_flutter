import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/models/models.dart';
import 'package:solvo_equations_painter/src/painting/painting.dart';
import 'package:solvo_equations_painter/src/sampling/sampling.dart';
import 'package:solvo_equations_painter/src/widgets/equations_graph_controller.dart';
import 'package:solvo_equations_painter/src/widgets/equations_graph_controls.dart';

/// {@template equations_graph}
/// Plots [functions] and marks [points] on an interactive Cartesian plane.
///
/// Users pan by dragging and zoom by pinching, with the mouse wheel, or with
/// the buttons along the bottom. Zooming keeps the point under the fingers or
/// the mouse where it is.
///
/// ```dart
/// double parabola(double x) => 2 * x * x - 6 * x + 1;
/// double line(double x) => x - 2;
///
/// EquationsGraph(
///   functions: const [
///     GraphFunction(evaluator: parabola, color: Colors.blue),
///     GraphFunction(evaluator: line, color: Colors.orange),
///   ],
///   points: const [
///     GraphPoint(x: 2, y: 0, color: Colors.orange, label: 'x₀ = 2'),
///   ],
/// )
/// ```
///
/// The graph fills the space it is given. Where that space is unbounded, as in
/// a `Column` or a `ListView`, it is at most [fallbackSize] in that direction.
/// {@endtemplate}
class EquationsGraph extends StatefulWidget {
  /// {@macro equations_graph}
  const new({
    this.functions = const [],
    this.points = const [],
    this.guides = const [],
    this.controller,
    this.range = 10,
    this.style,
    this.sampler = const FunctionSampler(),
    this.onEvaluationError,
    this.showZoomControls = true,
    this.showResetButton = true,
    this.tooltips = const EquationsGraphTooltips(),
    this.semanticsLabel,
    super.key,
  }) : assert(
         range >= GraphViewport.minRange && range <= GraphViewport.maxRange,
         'range must be between GraphViewport.minRange and maxRange',
       );

  /// The functions to plot, painted in order.
  ///
  /// When empty, only the plane is drawn.
  final List<GraphFunction> functions;

  /// The points to mark, painted in order above every function.
  ///
  /// Labels are painted after every point, so no point covers a label.
  final List<GraphPoint> points;

  /// The dashed lines to draw, painted in order below every function.
  final List<GraphGuide> guides;

  /// {@macro equations_graph_controller}
  ///
  /// When null, the graph creates its own, starting at [range].
  final EquationsGraphController? controller;

  /// The initial distance, in logical units, from the middle of the graph to
  /// its nearest edge.
  ///
  /// Only used when [controller] is null.
  final double range;

  /// {@macro equations_graph_style}
  ///
  /// When null, the style follows the ambient [Theme].
  final EquationsGraphStyle? style;

  /// {@macro function_sampler}
  final FunctionSampler sampler;

  /// {@macro curves_painter}
  final GraphFunctionErrorCallback? onEvaluationError;

  /// Whether to show the zoom in and zoom out buttons.
  final bool showZoomControls;

  /// Whether to show the button that resets panning and zooming.
  final bool showResetButton;

  /// {@macro equations_graph_tooltips}
  final EquationsGraphTooltips tooltips;

  /// What screen readers announce for the graph.
  ///
  /// Defaults to the number of functions and points, such as "Graph of 2
  /// functions" or "Graph of 1 function and 3 points".
  final String? semanticsLabel;

  /// The largest width or height of the graph when the available space in
  /// that direction is unbounded.
  static const fallbackSize = 300.0;

  /// How much one logical pixel of mouse wheel scrolling zooms.
  static const scrollZoomBase = 1.002;

  @override
  State<EquationsGraph> createState() => _EquationsGraphState();
}

class _EquationsGraphState extends State<EquationsGraph> {
  final _labelCache = AxisLabelCache();
  final _pointLabelCache = AxisLabelCache(capacity: 32);

  var _lastScale = 1.0;

  late EquationsGraphController _controller;
  EquationsGraphController? _ownedController;

  Size get _size => context.size ?? Size.zero;

  String get _semanticsLabel {
    final functions = _countOf(widget.functions.length, 'function');
    final points = widget.points.length;
    final description = points == 0
        ? functions
        : '$functions and ${_countOf(points, 'point')}';

    return widget.semanticsLabel ?? 'Graph of $description';
  }

  String _countOf(int count, String noun) {
    return '$count ${count == 1 ? noun : '${noun}s'}';
  }

  void _attachController() {
    _controller =
        widget.controller ??
        (_ownedController ??= EquationsGraphController(
          initialViewport: GraphViewport(range: widget.range),
        ));
  }

  void _handleScaleStart(ScaleStartDetails details) => _lastScale = 1;

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    final size = _size;
    final factor = details.scale / _lastScale;
    _lastScale = details.scale;

    var viewport = _controller.value.panBy(details.focalPointDelta, size);
    if (factor.isFinite && factor > 0 && factor != 1) {
      viewport = viewport.zoomAt(details.localFocalPoint, factor, size);
    }
    _controller.value = viewport;
  }

  /// How much [event] zooms, or null when it doesn't.
  ///
  /// Browsers send trackpad pinches as [PointerScaleEvent]s, and not as the
  /// gestures that the other platforms have.
  double? _zoomFactorOf(PointerSignalEvent event) {
    return switch (event) {
      PointerScaleEvent(:final scale) => scale,
      PointerScrollEvent(:final scrollDelta) when scrollDelta.dy != 0 =>
        math.pow(EquationsGraph.scrollZoomBase, -scrollDelta.dy).toDouble(),
      _ => null,
    };
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    final factor = _zoomFactorOf(event);
    if (factor == null) {
      return;
    }

    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      _controller.value = _controller.value.zoomAt(
        event.localPosition,
        factor,
        _size,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _attachController();
  }

  @override
  void didUpdateWidget(EquationsGraph oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      if (widget.controller != null) {
        _ownedController?.dispose();
        _ownedController = null;
      }
      _attachController();
    }

    final owned = _ownedController;
    if (owned != null && widget.range != oldWidget.range) {
      owned
        ..initialViewport = GraphViewport(range: widget.range)
        ..value = owned.value.copyWith(range: widget.range);
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    _labelCache.dispose();
    _pointLabelCache.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style =
        widget.style ??
        EquationsGraphStyle.fromTheme(
          Theme.of(context),
        );
    final showControls = widget.showZoomControls || widget.showResetButton;
    final textScaler = MediaQuery.textScalerOf(context);

    return LimitedBox(
      maxWidth: EquationsGraph.fallbackSize,
      maxHeight: EquationsGraph.fallbackSize,
      child: SizedBox.expand(
        child: Listener(
          onPointerSignal: _handlePointerSignal,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: _handleScaleStart,
            onScaleUpdate: _handleScaleUpdate,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Semantics(
                  label: _semanticsLabel,
                  image: true,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      foregroundPainter: PointsPainter(
                        viewport: _controller,
                        points: widget.points,
                        style: style,
                        labelCache: _pointLabelCache,
                        textScaler: textScaler,
                      ),
                      child: CustomPaint(
                        painter: GridPainter(
                          viewport: _controller,
                          style: style,
                          labelCache: _labelCache,
                          textScaler: textScaler,
                        ),
                        foregroundPainter: CurvesPainter(
                          viewport: _controller,
                          functions: widget.functions,
                          sampler: widget.sampler,
                          onError: widget.onEvaluationError,
                        ),
                        child: CustomPaint(
                          painter: GuidesPainter(
                            viewport: _controller,
                            guides: widget.guides,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (showControls)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: EquationsGraphControls(
                      onZoomIn: widget.showZoomControls
                          ? _controller.zoomIn
                          : null,
                      onZoomOut: widget.showZoomControls
                          ? _controller.zoomOut
                          : null,
                      onReset: widget.showResetButton
                          ? _controller.reset
                          : null,
                      tooltips: widget.tooltips,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
