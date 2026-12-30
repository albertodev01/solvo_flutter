import 'package:equatable/equatable.dart';

/// The farthest that a point can be from the axes, on both sides, to be shown
/// on a graph.
const maxPlotCoordinate = 1e6;

/// {@template plane_bounds}
/// A part of the Cartesian plane, where y values grow upwards.
/// {@endtemplate}
class PlaneBounds extends Equatable {
  /// {@macro plane_bounds}
  const new({
    required this.left,
    required this.right,
    required this.bottom,
    required this.top,
  });

  /// The smallest x value.
  final double left;

  /// The largest x value.
  final double right;

  /// The smallest y value.
  final double bottom;

  /// The largest y value.
  final double top;

  /// Whether none of the sides is infinitely far or undefined.
  bool get isFinite {
    return left.isFinite && right.isFinite && bottom.isFinite && top.isFinite;
  }

  @override
  List<Object?> get props => [left, right, bottom, top];
}
