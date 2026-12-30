import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/axis/axis.dart';
import 'package:solvo_equations_painter/src/models/models.dart';
import 'package:solvo_equations_painter/src/painting/axis_label_cache.dart';
import 'package:solvo_equations_painter/src/painting/equations_graph_style.dart';

/// {@template grid_painter}
/// Paints the grid, the x and y axes and their labels.
///
/// It repaints whenever [viewport] changes, without rebuilding any widget.
/// When an axis is off screen, its labels stay pinned to the nearest edge so
/// the scale is always readable.
/// {@endtemplate}
class GridPainter extends CustomPainter {
  /// {@macro grid_painter}
  new({
    required this.viewport,
    required this.style,
    required this.labelCache,
    this.textScaler = TextScaler.noScaling,
  }) : super(repaint: viewport);

  /// The visible part of the plane.
  final ValueListenable<GraphViewport> viewport;

  /// {@macro equations_graph_style}
  final EquationsGraphStyle style;

  /// Where laid-out labels are kept between frames.
  final AxisLabelCache labelCache;

  /// Scales the labels with the user's text size setting.
  final TextScaler textScaler;

  /// The gap between an axis and its labels, in logical pixels.
  static const labelGap = 4.0;

  /// The space around each label filled with the label background color.
  static const labelPadding = 1.0;

  late final _gridPaint = Paint()
    ..color = style.gridColor
    ..strokeWidth = style.gridStrokeWidth;

  late final _axisPaint = Paint()
    ..color = style.axisColor
    ..strokeWidth = style.axisStrokeWidth;

  late final _labelBackgroundPaint = Paint()
    ..color = style.labelBackgroundColor;

  void _paintGridLines(Canvas canvas, Size size, _Grid grid) {
    for (final value in grid.xTicks) {
      if (value != 0) {
        final x = grid.origin.dx + value * grid.pixelsPerUnitX;
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), _gridPaint);
      }
    }

    for (final value in grid.yTicks) {
      if (value != 0) {
        final y = grid.origin.dy - value * grid.pixelsPerUnitY;
        canvas.drawLine(Offset(0, y), Offset(size.width, y), _gridPaint);
      }
    }
  }

  void _paintAxes(Canvas canvas, Size size, Offset origin) {
    if (origin.dy >= 0 && origin.dy <= size.height) {
      canvas.drawLine(
        Offset(0, origin.dy),
        Offset(size.width, origin.dy),
        _axisPaint,
      );
    }

    if (origin.dx >= 0 && origin.dx <= size.width) {
      canvas.drawLine(
        Offset(origin.dx, 0),
        Offset(origin.dx, size.height),
        _axisPaint,
      );
    }
  }

  void _paintXLabels(Canvas canvas, Size size, _Grid grid) {
    for (final value in grid.xTicks) {
      final painter = _labelFor(value, grid.stepX);
      final x = grid.origin.dx + value * grid.pixelsPerUnitX;
      final left = _keepInside(
        x - painter.width / 2,
        size.width,
        painter.width,
      );
      final top = _pin(grid.origin.dy + labelGap, size.height, painter.height);

      _paintLabel(canvas, painter, Offset(left, top));
    }
  }

  void _paintYLabels(Canvas canvas, Size size, _Grid grid) {
    for (final value in grid.yTicks) {
      if (value != 0) {
        final painter = _labelFor(value, grid.stepY);
        final y = grid.origin.dy - value * grid.pixelsPerUnitY;
        final left = _pin(
          grid.origin.dx - painter.width - labelGap,
          size.width,
          painter.width,
        );

        final top = _keepInside(
          y - painter.height / 2,
          size.height,
          painter.height,
        );

        _paintLabel(canvas, painter, Offset(left, top));
      }
    }
  }

  TextPainter _labelFor(double value, double step) {
    return labelCache.painterFor(
      formatAxisLabel(value, step),
      style.labelStyle,
      textScaler,
    );
  }

  /// Keeps a label of [extent] inside `[0, available]`, [labelGap] away from
  /// the edges.
  double _pin(double position, double available, double extent) {
    final max = available - extent - labelGap;
    return math.min(math.max(position, labelGap), max);
  }

  /// Keeps a label of [extent] fully inside `[0, available]`, so labels of
  /// ticks on the edges aren't cut in half.
  double _keepInside(double position, double available, double extent) {
    return math.min(math.max(position, 0), available - extent);
  }

  void _paintLabel(Canvas canvas, TextPainter painter, Offset offset) {
    final background = (offset & painter.size).inflate(labelPadding);
    canvas.drawRect(background, _labelBackgroundPaint);
    painter.paint(canvas, offset);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    final grid = _Grid.of(viewport.value, size, style.minGridSpacing);

    _paintGridLines(canvas, size, grid);
    _paintAxes(canvas, size, grid.origin);
    _paintXLabels(canvas, size, grid);
    _paintYLabels(canvas, size, grid);
  }

  @override
  bool shouldRepaint(GridPainter oldDelegate) {
    return viewport != oldDelegate.viewport ||
        style != oldDelegate.style ||
        labelCache != oldDelegate.labelCache ||
        textScaler != oldDelegate.textScaler;
  }
}

/// The grid lines of one frame, in both logical and screen terms.
class _Grid {
  factory of(GraphViewport viewport, Size size, double minSpacing) {
    final pixelsPerUnitX = viewport.pixelsPerUnit(size);
    final pixelsPerUnitY = viewport.pixelsPerUnitY(size);
    final stepX = niceStep(minSpacing / pixelsPerUnitX);
    final stepY = niceStep(minSpacing / pixelsPerUnitY);
    final bounds = viewport.visibleBounds(size);

    return _Grid._(
      origin: viewport.toScreen(Offset.zero, size),
      pixelsPerUnitX: pixelsPerUnitX,
      pixelsPerUnitY: pixelsPerUnitY,
      stepX: stepX,
      stepY: stepY,
      xTicks: tickValues(min: bounds.left, max: bounds.right, step: stepX),
      yTicks: tickValues(min: bounds.top, max: bounds.bottom, step: stepY),
    );
  }

  const new _({
    required this.origin,
    required this.pixelsPerUnitX,
    required this.pixelsPerUnitY,
    required this.stepX,
    required this.stepY,
    required this.xTicks,
    required this.yTicks,
  });

  final Offset origin;
  final double pixelsPerUnitX;
  final double pixelsPerUnitY;
  final double stepX;
  final double stepY;
  final List<double> xTicks;
  final List<double> yTicks;
}
