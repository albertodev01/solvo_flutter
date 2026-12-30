import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/models/models.dart';

/// {@template guides_painter}
/// Paints [guides] over the visible part of the plane.
///
/// It repaints whenever [viewport] changes, without rebuilding any widget.
/// Dashes have the same length at every zoom level.
/// {@endtemplate}
class GuidesPainter extends CustomPainter {
  /// {@macro guides_painter}
  new({
    required this.viewport,
    required this.guides,
  }) : super(repaint: viewport);

  /// The visible part of the plane.
  final ValueListenable<GraphViewport> viewport;

  /// The guides to draw, in painting order.
  final List<GraphGuide> guides;

  /// The length of each dash, in logical pixels.
  static const dash = 5.0;

  /// The space between two dashes, in logical pixels.
  static const gap = 5.0;

  void _paintGuide(Canvas canvas, Size size, GraphGuide guide) {
    final start = viewport.value.toScreen(guide.start, size);
    final end = viewport.value.toScreen(guide.end, size);
    final delta = end - start;
    final length = delta.distance;
    if (!length.isFinite || length == 0) {
      return;
    }

    // A guide can be much longer than the graph, so only the dashes that are
    // visible are drawn.
    final bounds = (Offset.zero & size).inflate(guide.strokeWidth);
    final visible = _visiblePart(start, delta, bounds);
    if (visible == null) {
      return;
    }

    final (first, last) = visible;
    final direction = delta / length;
    final path = Path();
    void addLine(double from, double to) {
      final lineStart = start + direction * from;
      final lineEnd = start + direction * to;
      path
        ..moveTo(lineStart.dx, lineStart.dy)
        ..lineTo(lineEnd.dx, lineEnd.dy);
    }

    if (guide.isDashed) {
      final firstDash = (first * length / (dash + gap)).floor() * (dash + gap);
      for (var at = firstDash; at < last * length; at += dash + gap) {
        addLine(at, math.min(at + dash, length));
      }
    } else {
      addLine(first * length, last * length);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = guide.color
        ..strokeWidth = guide.strokeWidth
        ..style = PaintingStyle.stroke,
    );
  }

  /// Where the line from [start] to `start + delta` enters and leaves
  /// [bounds], as fractions of its length, or null when it stays outside.
  static (double, double)? _visiblePart(
    Offset start,
    Offset delta,
    Rect bounds,
  ) {
    var first = 0.0;
    var last = 1.0;

    for (final (position, change, low, high) in [
      (start.dx, delta.dx, bounds.left, bounds.right),
      (start.dy, delta.dy, bounds.top, bounds.bottom),
    ]) {
      if (change == 0) {
        if (position < low || position > high) {
          return null;
        }
        continue;
      }

      final atLow = (low - position) / change;
      final atHigh = (high - position) / change;
      first = math.max(first, math.min(atLow, atHigh));
      last = math.min(last, math.max(atLow, atHigh));
    }

    return first < last ? (first, last) : null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || guides.isEmpty) {
      return;
    }

    canvas
      ..save()
      ..clipRect(Offset.zero & size);

    for (final guide in guides) {
      _paintGuide(canvas, size, guide);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(GuidesPainter oldDelegate) {
    return viewport != oldDelegate.viewport ||
        !listEquals(guides, oldDelegate.guides);
  }
}
