import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart';

/// {@template graph_viewport}
/// The part of the Cartesian plane that is visible on screen.
///
/// [center] is the logical point shown in the middle of the graph and [range]
/// is the distance, in logical units, from the middle to the nearest edge.
/// By default both axes share one scale, so circles stay round and `y = x` is
/// drawn at 45 degrees: on a 400×800 graph with a range of 10, x goes from -10
/// to 10 and y from -20 to 20.
///
/// A [yScale] other than 1 stretches or squeezes the y axis, which helps when
/// a function is much taller than it is wide. [GraphViewport.fit] picks the
/// one that shows a whole rectangle.
///
/// The viewport is stored in logical units rather than pixels, so resizing
/// or rotating the graph keeps the same point in the middle.
/// {@endtemplate}
class GraphViewport extends Equatable {
  /// {@macro graph_viewport}
  const new({
    this.center = Offset.zero,
    this.range = 10,
    this.yScale = 1,
  }) : assert(
         range >= minRange && range <= maxRange,
         'range must be between minRange and maxRange',
       ),
       assert(yScale > 0, 'yScale must be positive');

  /// The view in which [bounds] fills a graph of [size], with a different
  /// scale on each axis when their proportions differ.
  ///
  /// [bounds] is in logical units, like [visibleBounds]: its `top` is the
  /// smallest y value. Where it is too wide or too narrow for [range], the
  /// view has the closest width possible and the same center. An empty
  /// [bounds] or [size] can't be filled, so only the center is used.
  factory fit(Rect bounds, Size size) {
    if (bounds.isEmpty || size.isEmpty) {
      return GraphViewport(center: bounds.center);
    }

    final range = bounds.width * size.shortestSide / size.width / 2;
    final viewport = GraphViewport(
      center: bounds.center,
      range: range.clamp(minRange, maxRange),
    );

    return viewport.copyWith(
      yScale: size.height / bounds.height / viewport.pixelsPerUnit(size),
    );
  }

  /// The smallest [range], which is the most zoomed-in view.
  static const minRange = 0.5;

  /// The largest [range], which is the most zoomed-out view.
  ///
  /// It is larger than [maxCoordinate], so that a single view can have both
  /// the farthest points and the axes.
  static const maxRange = 1e7;

  /// The largest absolute value of either [center] coordinate, when both axes
  /// have the same scale.
  ///
  /// For y it is divided by [yScale], so that the view can move equally far on
  /// screen in both directions.
  static const maxCoordinate = 1e6;

  /// The logical point in the middle of the graph.
  final Offset center;

  /// The distance in logical units from [center] to the nearest edge,
  /// measured on the scale of the x axis.
  final double range;

  /// How many times longer one unit is on the y axis than on the x axis.
  final double yScale;

  /// How many logical pixels one unit of the x axis takes on a graph of
  /// [size].
  ///
  /// Returns `0` for an empty [size].
  double pixelsPerUnit(Size size) => size.shortestSide / (2 * range);

  /// How many logical pixels one unit of the y axis takes on a graph of
  /// [size].
  ///
  /// Returns `0` for an empty [size].
  double pixelsPerUnitY(Size size) => pixelsPerUnit(size) * yScale;

  /// Converts a logical point to a position on a graph of [size].
  Offset toScreen(Offset logical, Size size) {
    return Offset(
      size.width / 2 + (logical.dx - center.dx) * pixelsPerUnit(size),
      size.height / 2 - (logical.dy - center.dy) * pixelsPerUnitY(size),
    );
  }

  /// Converts a position on a graph of [size] to a logical point.
  ///
  /// Returns [center] for an empty [size], where no position is meaningful.
  Offset toLogical(Offset screen, Size size) {
    if (size.isEmpty) {
      return center;
    }

    return Offset(
      center.dx + (screen.dx - size.width / 2) / pixelsPerUnit(size),
      center.dy - (screen.dy - size.height / 2) / pixelsPerUnitY(size),
    );
  }

  /// The logical rectangle visible on a graph of [size].
  ///
  /// The rectangle is in logical units, so its `top` is the smallest visible
  /// y value and its `bottom` the largest.
  Rect visibleBounds(Size size) {
    final topLeft = toLogical(Offset.zero, size);
    final bottomRight = toLogical(Offset(size.width, size.height), size);

    return Rect.fromLTRB(
      topLeft.dx,
      bottomRight.dy,
      bottomRight.dx,
      topLeft.dy,
    );
  }

  /// Moves the view so that the content follows a drag of [screenDelta]
  /// logical pixels on a graph of [size].
  GraphViewport panBy(Offset screenDelta, Size size) {
    if (size.isEmpty) {
      return this;
    }

    return _copyClamped(
      center: Offset(
        center.dx - screenDelta.dx / pixelsPerUnit(size),
        center.dy + screenDelta.dy / pixelsPerUnitY(size),
      ),
    );
  }

  /// Zooms in by [factor] around the middle of the graph.
  ///
  /// A [factor] above 1 zooms in, below 1 zooms out.
  GraphViewport zoomBy(double factor) => _copyClamped(range: range / factor);

  /// Zooms in by [factor] keeping the logical point under [focalPoint] fixed,
  /// so the content under a finger or the mouse stays where it is.
  ///
  /// A [factor] above 1 zooms in, below 1 zooms out.
  GraphViewport zoomAt(Offset focalPoint, double factor, Size size) {
    if (size.isEmpty) {
      return zoomBy(factor);
    }

    final anchor = toLogical(focalPoint, size);
    final zoomed = zoomBy(factor);
    final scaleX = zoomed.pixelsPerUnit(size);
    final scaleY = zoomed.pixelsPerUnitY(size);

    return zoomed._copyClamped(
      center: Offset(
        anchor.dx - (focalPoint.dx - size.width / 2) / scaleX,
        anchor.dy + (focalPoint.dy - size.height / 2) / scaleY,
      ),
    );
  }

  /// Returns a copy with the given fields replaced.
  ///
  /// Unlike panning and zooming, this does not clamp: values out of bounds
  /// fail the constructor's assertion.
  GraphViewport copyWith({Offset? center, double? range, double? yScale}) {
    return GraphViewport(
      center: center ?? this.center,
      range: range ?? this.range,
      yScale: yScale ?? this.yScale,
    );
  }

  GraphViewport _copyClamped({Offset? center, double? range}) {
    final newCenter = center ?? this.center;
    final newRange = range ?? this.range;

    return GraphViewport(
      center: Offset(
        _clampCoordinate(newCenter.dx, maxCoordinate),
        _clampCoordinate(newCenter.dy, maxCoordinate / yScale),
      ),
      range: newRange.isNaN ? this.range : newRange.clamp(minRange, maxRange),
      yScale: yScale,
    );
  }

  double _clampCoordinate(double value, double limit) {
    if (value.isNaN) {
      return 0;
    }

    return math.max(-limit, math.min(limit, value));
  }

  @override
  List<Object?> get props => [center, range, yScale];
}
