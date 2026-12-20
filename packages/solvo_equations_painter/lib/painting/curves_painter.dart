import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/models/models.dart';
import 'package:solvo_equations_painter/sampling/sampling.dart';

/// {@template curves_painter}
/// Paints [functions] over the visible part of the plane.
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

  /// The visible part of the plane.
  final ValueListenable<GraphViewport> viewport;

  /// The functions to draw, in painting order.
  final List<GraphFunction> functions;

  /// {@macro function_sampler}
  final FunctionSampler sampler;

  /// Called with the first error thrown by each function.
  final GraphFunctionErrorCallback? onError;

  final _paints = <GraphFunction, Paint>{};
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

    final current = viewport.value;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);

    for (final function in functions) {
      final polylines = sampler.sample(
        evaluator: function.evaluator,
        viewport: current,
        size: size,
        onError: (error, stackTrace) => _report(function, error, stackTrace),
      );

      if (polylines.isNotEmpty) {
        final path = Path();
        for (final polyline in polylines) {
          path.addPolygon(polyline, false);
        }
        canvas.drawPath(path, _paintFor(function));
      }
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
