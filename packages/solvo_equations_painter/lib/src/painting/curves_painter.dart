import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/models/models.dart';
import 'package:solvo_equations_painter/src/sampling/sampling.dart';

/// {@template curves_painter}
/// Paints [functions] over the visible part of the plane.
///
/// Areas are painted below every curve, so that they don't tint the others.
///
/// It repaints whenever [viewport] changes, without rebuilding any widget.
/// Curves are clipped to the graph's bounds.
///
/// When a function throws, the first error is passed to [onError], or
/// reported through [FlutterError.reportError] when [onError] is null. Later
/// errors from the same function are not reported again by this painter.
/// {@endtemplate}
class CurvesPainter extends CustomPainter {
  /// {@macro curves_painter}
  new({
    required this.viewport,
    required this.functions,
    this.sampler = const FunctionSampler(),
    this.onError,
  }) : super(repaint: viewport);

  /// The opacity of the area of a function, relative to its curve.
  static const areaOpacity = 0.20;

  /// The visible part of the plane.
  final ValueListenable<GraphViewport> viewport;

  /// The functions to draw, in painting order.
  final List<GraphFunction> functions;

  /// {@macro function_sampler}
  final FunctionSampler sampler;

  /// Called with the first error thrown by each function.
  final GraphFunctionErrorCallback? onError;

  final _paints = <GraphFunction, Paint>{};
  final _areaPaints = <GraphFunction, Paint>{};
  final _reported = <GraphFunction>{};

  Paint _paintFor(GraphFunction function) {
    return _paints.putIfAbsent(
      function,
      () => Paint()
        ..color = function.color
        ..strokeWidth = function.strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  Paint _areaPaintFor(GraphFunction function) {
    final color = function.color;

    return _areaPaints.putIfAbsent(
      function,
      () => Paint()..color = color.withValues(alpha: color.a * areaOpacity),
    );
  }

  void _paintArea(Canvas canvas, Size size, GraphFunction function) {
    final polygons = sampler.sampleArea(
      evaluator: function.evaluator,
      viewport: viewport.value,
      size: size,
      start: function.areaStart,
      end: function.areaEnd,
      onError: (error, stackTrace) => _report(function, error, stackTrace),
    );
    _drawPolygons(canvas, polygons, _areaPaintFor(function));
  }

  void _paintCurve(Canvas canvas, Size size, GraphFunction function) {
    final polylines = sampler.sample(
      evaluator: function.evaluator,
      viewport: viewport.value,
      size: size,
      onError: (error, stackTrace) => _report(function, error, stackTrace),
    );
    _drawPolygons(canvas, polylines, _paintFor(function));
  }

  /// Draws all of [polygons] in one path, without closing them: filling a path
  /// closes it anyway.
  void _drawPolygons(Canvas canvas, List<List<Offset>> polygons, Paint paint) {
    if (polygons.isEmpty) {
      return;
    }

    final path = Path();
    for (final polygon in polygons) {
      path.addPolygon(polygon, false);
    }
    canvas.drawPath(path, paint);
  }

  void _report(GraphFunction function, Object error, StackTrace stackTrace) {
    if (!_reported.add(function)) {
      return;
    }

    final onError = this.onError;
    if (onError != null) {
      onError(function, error, stackTrace);
      return;
    }

    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'solvo_equations_painter',
        context: ErrorDescription('while evaluating a GraphFunction'),
      ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || functions.isEmpty) {
      return;
    }

    canvas
      ..save()
      ..clipRect(Offset.zero & size);

    for (final function in functions.where((value) => value.showArea)) {
      _paintArea(canvas, size, function);
    }
    for (final function in functions) {
      _paintCurve(canvas, size, function);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(CurvesPainter oldDelegate) {
    return viewport != oldDelegate.viewport ||
        sampler != oldDelegate.sampler ||
        !listEquals(functions, oldDelegate.functions);
  }
}
