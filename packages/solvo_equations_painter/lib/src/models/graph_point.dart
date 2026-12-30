import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart';

/// How a [GraphPoint] is drawn.
enum GraphPointStyle {
  /// A solid disc in the point's color.
  filled,

  /// A ring in the point's color around a hollow middle.
  outlined,
}

/// {@template graph_point}
/// A point to mark on the Cartesian plane, with an optional [label] shown
/// above it. For example, this marks the root of `cos(x) - x`:
///
/// ```dart
/// const root = GraphPoint(
///   x: 0.739085,
///   y: 0,
///   color: Colors.orange,
///   style: GraphPointStyle.outlined,
///   label: 'root = 0.739085..',
/// );
/// ```
///
/// Points with a coordinate that is not finite are not drawn.
/// {@endtemplate}
class GraphPoint extends Equatable {
  /// {@macro graph_point}
  const new({
    required this.x,
    required this.y,
    required this.color,
    this.label,
    this.style = GraphPointStyle.filled,
    this.radius = 6,
    this.strokeWidth = 2.5,
  }) : assert(radius > 0, 'radius must be positive'),
       assert(strokeWidth > 0, 'strokeWidth must be positive');

  /// The logical x coordinate of the point.
  final double x;

  /// The logical y coordinate of the point.
  final double y;

  /// The color of the disc, or of the ring when [style] is
  /// [GraphPointStyle.outlined].
  final Color color;

  /// The text shown above the point, or nothing when null.
  final String? label;

  /// Whether the point is a solid disc or a ring.
  final GraphPointStyle style;

  /// The distance in logical pixels from the middle of the point to its outer
  /// edge.
  final double radius;

  /// The width of the ring in logical pixels, used only when [style] is
  /// [GraphPointStyle.outlined].
  final double strokeWidth;

  /// The logical position of the point.
  Offset get position => Offset(x, y);

  /// Returns a copy of this point with the given fields replaced.
  GraphPoint copyWith({
    double? x,
    double? y,
    Color? color,
    String? label,
    GraphPointStyle? style,
    double? radius,
    double? strokeWidth,
  }) {
    return GraphPoint(
      x: x ?? this.x,
      y: y ?? this.y,
      color: color ?? this.color,
      label: label ?? this.label,
      style: style ?? this.style,
      radius: radius ?? this.radius,
      strokeWidth: strokeWidth ?? this.strokeWidth,
    );
  }

  @override
  List<Object?> get props => [x, y, color, label, style, radius, strokeWidth];
}
