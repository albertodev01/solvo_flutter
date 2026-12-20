import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart';
import 'package:solvo_equations_painter/models/function_evaluator.dart';

/// {@template graph_function}
/// A function to plot on the Cartesian plane, with how to draw it.
///
/// Two functions are equal when their [evaluator], [color] and [strokeWidth]
/// are. Closures created inside `build` are new objects every time, so prefer
/// top-level functions, static methods or closures stored in a field: the
/// graph then skips repainting when nothing changed. For example:
///
/// ```dart
/// double parabola(double x) => x * x - 3;
/// const function = GraphFunction(evaluator: parabola, color: Colors.blue);
/// ```
/// {@endtemplate}
class GraphFunction extends Equatable {
  /// {@macro graph_function}
  const new({
    required this.evaluator,
    required this.color,
    this.strokeWidth = 2,
  }) : assert(strokeWidth > 0, 'strokeWidth must be positive');

  /// {@macro function_evaluator}
  final FunctionEvaluator evaluator;

  /// The color of the curve.
  final Color color;

  /// The width of the curve in logical pixels.
  final double strokeWidth;

  /// Returns a copy of this function with the given fields replaced.
  GraphFunction copyWith({
    FunctionEvaluator? evaluator,
    Color? color,
    double? strokeWidth,
  }) {
    return GraphFunction(
      evaluator: evaluator ?? this.evaluator,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
    );
  }

  @override
  List<Object?> get props => [evaluator, color, strokeWidth];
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
