import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/models/models.dart';
import 'package:solvo_equations_painter/src/painting/axis_label_cache.dart';
import 'package:solvo_equations_painter/src/painting/equations_graph_style.dart';

/// {@template points_painter}
/// Paints [points] and their labels over the visible part of the plane. It
/// repaints whenever [viewport] changes, without rebuilding any widget.
/// {@endtemplate}
class PointsPainter extends CustomPainter {
  /// {@macro points_painter}
  new({
    required this.viewport,
    required this.points,
    required this.style,
    required this.labelCache,
    this.textScaler = TextScaler.noScaling,
  }) : super(repaint: viewport);

  /// The visible part of the plane.
  final ValueListenable<GraphViewport> viewport;

  /// The points to draw, in painting order.
  final List<GraphPoint> points;

  /// {@macro equations_graph_style}
  final EquationsGraphStyle style;

  /// Where laid-out labels are kept between frames.
  final AxisLabelCache labelCache;

  /// Scales the labels with the user's text size setting.
  final TextScaler textScaler;

  /// The gap between a point's edge and its label, in logical pixels.
  static const labelGap = 6.0;

  /// The space between a label's text and the edge of its box.
  static const labelPadding = EdgeInsets.symmetric(horizontal: 8, vertical: 3);

  /// The corner radius of the box behind each label.
  static const labelRadius = Radius.circular(10);

  final _paints = <GraphPoint, Paint>{};

  late final _fillPaint = Paint()..color = style.outlinedPointFillColor;
  late final _labelBackgroundPaint = Paint()
    ..color = style.pointLabelBackgroundColor;

  Paint _paintFor(GraphPoint point) {
    return _paints.putIfAbsent(point, () {
      final paint = Paint()..color = point.color;
      if (point.style == GraphPointStyle.outlined) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = point.strokeWidth;
      }
      return paint;
    });
  }

  void _paintPoint(Canvas canvas, GraphPoint point, Offset center) {
    switch (point.style) {
      case GraphPointStyle.filled:
        canvas.drawCircle(
          center,
          point.radius,
          _paintFor(point),
        );
      case GraphPointStyle.outlined:
        final ringRadius = math.max<double>(
          point.radius - point.strokeWidth / 2,
          0,
        );
        canvas
          ..drawCircle(center, ringRadius, _fillPaint)
          ..drawCircle(center, ringRadius, _paintFor(point));
    }
  }

  void _paintLabel(
    Canvas canvas,
    Size size,
    GraphPoint point,
    Offset center,
    String label,
  ) {
    final painter = labelCache.painterFor(
      label,
      style.pointLabelStyle,
      textScaler,
    );
    final boxSize = labelPadding.inflateSize(painter.size);

    final above = center.dy - point.radius - labelGap - boxSize.height;
    final top = above >= 0 ? above : center.dy + point.radius + labelGap;
    final left = math.min(
      math.max<double>(center.dx - boxSize.width / 2, 0),
      size.width - boxSize.width,
    );

    final box = Offset(left, top) & boxSize;
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, labelRadius),
      _labelBackgroundPaint,
    );
    painter.paint(canvas, box.topLeft + labelPadding.topLeft);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || points.isEmpty) {
      return;
    }

    final current = viewport.value;
    final bounds = Offset.zero & size;
    final visible = <(GraphPoint, Offset)>[];

    for (final point in points) {
      if (point.x.isFinite && point.y.isFinite) {
        final center = current.toScreen(point.position, size);
        if (bounds.inflate(point.radius).contains(center)) {
          visible.add((point, center));
        }
      }
    }

    if (visible.isEmpty) {
      return;
    }

    canvas
      ..save()
      ..clipRect(bounds);

    for (final (point, center) in visible) {
      _paintPoint(canvas, point, center);
    }

    for (final (point, center) in visible) {
      final label = point.label;
      if (label != null && label.isNotEmpty) {
        _paintLabel(canvas, size, point, center, label);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(PointsPainter oldDelegate) {
    return viewport != oldDelegate.viewport ||
        style != oldDelegate.style ||
        labelCache != oldDelegate.labelCache ||
        textScaler != oldDelegate.textScaler ||
        !listEquals(points, oldDelegate.points);
  }
}
