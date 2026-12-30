import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart';

/// {@template graph_guide}
/// A line between two points of the Cartesian plane, to help reading the
/// graph. For example, this links a point of a curve to the x axis:
///
/// ```dart
/// const guide = GraphGuide(
///   start: Offset(2, 4),
///   end: Offset(2, 0),
///   color: Colors.grey,
/// );
/// ```
///
/// Set [isDashed] to false for a line that is part of the graph but isn't a
/// function of x, such as `x = 3`.
///
/// Guides with a coordinate that is not finite are not drawn.
/// {@endtemplate}
class GraphGuide extends Equatable {
  /// {@macro graph_guide}
  const new({
    required this.start,
    required this.end,
    required this.color,
    this.strokeWidth = 1.5,
    this.isDashed = true,
  }) : assert(strokeWidth > 0, 'strokeWidth must be positive');

  /// The logical point where the line starts.
  final Offset start;

  /// The logical point where the line ends.
  final Offset end;

  /// The color of the line.
  final Color color;

  /// The width of the line in logical pixels.
  final double strokeWidth;

  /// Whether the line is made of dashes, instead of being solid.
  final bool isDashed;

  /// Returns a copy of this guide with the given fields replaced.
  GraphGuide copyWith({
    Offset? start,
    Offset? end,
    Color? color,
    double? strokeWidth,
    bool? isDashed,
  }) {
    return GraphGuide(
      start: start ?? this.start,
      end: end ?? this.end,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      isDashed: isDashed ?? this.isDashed,
    );
  }

  @override
  List<Object?> get props => [start, end, color, strokeWidth, isDashed];
}
