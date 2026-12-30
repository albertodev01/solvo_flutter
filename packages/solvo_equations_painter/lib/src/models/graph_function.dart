import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart';
import 'package:solvo_equations_painter/src/models/function_evaluator.dart';

/// {@template graph_function}
/// A function to plot on the Cartesian plane, with how to draw it.
///
/// Two functions are equal when all of their fields are. Closures created
/// inside `build` are new objects every time, so prefer top-level functions,
/// static methods or closures stored in a field: the graph then skips
/// repainting when nothing changed. For example:
///
/// ```dart
/// double parabola(double x) => x * x - 3;
/// const function = GraphFunction(evaluator: parabola, color: Colors.blue);
/// ```
///
/// Set [showArea] to color the area between the curve and the x axis, for
/// example to show a definite integral. [areaStart] and [areaEnd] limit it to
/// an interval:
///
/// ```dart
/// const integral = GraphFunction(
///   evaluator: parabola,
///   color: Colors.blue,
///   showArea: true,
///   areaStart: 2,
///   areaEnd: 4,
/// );
/// ```
/// {@endtemplate}
class GraphFunction extends Equatable {
  /// {@macro graph_function}
  const new({
    required this.evaluator,
    required this.color,
    this.strokeWidth = 2,
    this.showArea = false,
    this.areaStart = double.negativeInfinity,
    this.areaEnd = double.infinity,
  }) : assert(strokeWidth > 0, 'strokeWidth must be positive'),
       assert(areaStart <= areaEnd, 'areaStart must not be after areaEnd');

  /// {@macro function_evaluator}
  final FunctionEvaluator evaluator;

  /// The color of the curve.
  final Color color;

  /// The width of the curve in logical pixels.
  final double strokeWidth;

  /// Whether the area between the curve and the x axis is colored, from
  /// [areaStart] to [areaEnd].
  ///
  /// It has a lighter version of [color]. Where the curve is below the x axis,
  /// the area is above the curve.
  final bool showArea;

  /// The x coordinate where the area starts, used only when [showArea] is
  /// true.
  ///
  /// By default, the area has no limit on the left.
  final double areaStart;

  /// The x coordinate where the area ends, used only when [showArea] is true.
  ///
  /// By default, the area has no limit on the right.
  final double areaEnd;

  /// Returns a copy of this function with the given fields replaced.
  GraphFunction copyWith({
    FunctionEvaluator? evaluator,
    Color? color,
    double? strokeWidth,
    bool? showArea,
    double? areaStart,
    double? areaEnd,
  }) {
    return GraphFunction(
      evaluator: evaluator ?? this.evaluator,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      showArea: showArea ?? this.showArea,
      areaStart: areaStart ?? this.areaStart,
      areaEnd: areaEnd ?? this.areaEnd,
    );
  }

  @override
  List<Object?> get props => [
    evaluator,
    color,
    strokeWidth,
    showArea,
    areaStart,
    areaEnd,
  ];
}

/// Called when evaluating [function] throws [error].
///
/// The graph reports each failing function once rather than on every frame,
/// and leaves a gap where the evaluation failed.
typedef GraphFunctionErrorCallback = void Function(
  GraphFunction function,
  Object error,
  StackTrace stackTrace,
);
