import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart';

/// {@template graph_viewport}
/// The part of the Cartesian plane that is visible on screen.
///
/// [center] is the logical point shown in the middle of the graph and [range]
/// is the distance, in logical units, from the middle to the nearest edge.
/// Both axes share one scale, so circles stay round and `y = x` is drawn at
/// 45 degrees: on a 400×800 graph with a range of 10, x goes from -10 to 10
/// and y from -20 to 20.
///
/// The viewport is stored in logical units rather than pixels, so resizing
/// or rotating the graph keeps the same point in the middle.
/// {@endtemplate}
class GraphViewport extends Equatable {
  /// {@macro graph_viewport}
  const new({
    this.center = Offset.zero,
    this.range = 10,
  }) : assert(
         range >= minRange && range <= maxRange,
         'range must be between minRange and maxRange',
       );

  /// The smallest [range], which is the most zoomed-in view.
  static const minRange = 0.5;

  /// The largest [range], which is the most zoomed-out view.
  static const maxRange = 100.0;

  /// The largest absolute value of either [center] coordinate.
  static const maxCoordinate = 1e6;

  /// The logical point in the middle of the graph.
  final Offset center;

  /// The distance in logical units from [center] to the nearest edge.
  final double range;

  /// How many logical pixels one logical unit takes on a graph of [size].
  ///
  /// Returns `0` for an empty [size].
  double pixelsPerUnit(Size size) => size.shortestSide / (2 * range);

  /// Converts a logical point to a position on a graph of [size].
  Offset toScreen(Offset logical, Size size) {
    final scale = pixelsPerUnit(size);

    return Offset(
      size.width / 2 + (logical.dx - center.dx) * scale,
      size.height / 2 - (logical.dy - center.dy) * scale,
    );
  }

  /// Converts a position on a graph of [size] to a logical point.
  ///
  /// Returns [center] for an empty [size], where no position is meaningful.
  Offset toLogical(Offset screen, Size size) {
    if (size.isEmpty) {
      return center;
    }

    final scale = pixelsPerUnit(size);

    return Offset(
      center.dx + (screen.dx - size.width / 2) / scale,
      center.dy - (screen.dy - size.height / 2) / scale,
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

    final scale = pixelsPerUnit(size);

    return _copyClamped(
      center: Offset(
        center.dx - screenDelta.dx / scale,
        center.dy + screenDelta.dy / scale,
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
    final scale = zoomed.pixelsPerUnit(size);

    return zoomed._copyClamped(
      center: Offset(
        anchor.dx - (focalPoint.dx - size.width / 2) / scale,
        anchor.dy + (focalPoint.dy - size.height / 2) / scale,
      ),
    );
  }

  /// Returns a copy with the given fields replaced.
  ///
  /// Unlike panning and zooming, this does not clamp: values out of bounds
  /// fail the constructor's assertion.
  GraphViewport copyWith({Offset? center, double? range}) {
    return GraphViewport(
      center: center ?? this.center,
      range: range ?? this.range,
    );
  }

  GraphViewport _copyClamped({Offset? center, double? range}) {
    final newCenter = center ?? this.center;
    final newRange = range ?? this.range;

    return GraphViewport(
      center: Offset(
        _clampCoordinate(newCenter.dx),
        _clampCoordinate(newCenter.dy),
      ),
      range: newRange.isNaN ? this.range : newRange.clamp(minRange, maxRange),
    );
  }

  double _clampCoordinate(double value) {
    if (value.isNaN) {
      return 0;
    }

    return math.max(-maxCoordinate, math.min(maxCoordinate, value));
  }

  @override
  List<Object?> get props => [center, range];
}
