import 'dart:ui' show Offset;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/app/extensions/double_extension.dart';
import 'package:solvo_app/features/plot/model/plot_function.dart';

/// {@template plot_trace}
/// The point of a curve that the user is reading.
/// {@endtemplate}
class PlotTrace extends Equatable {
  /// {@macro plot_trace}
  const new({
    required this.functionId,
    required this.colorIndex,
    required this.position,
  });

  /// How many digits the coordinates are rounded to.
  static const _digits = 4;

  /// How many points are checked on each side of the tapped one.
  static const _steps = 32;

  /// The [PlotFunction.id] of the curve.
  final int functionId;

  /// The [PlotFunction.colorIndex] of the curve.
  final int colorIndex;

  /// The point on the curve.
  final Offset position;

  /// The coordinates, such as `(1.571 ; 1)`.
  String get label {
    final x = position.dx.format(digits: _digits);
    final y = position.dy.format(digits: _digits);
    return '($x ; $y)';
  }

  /// Returns the point closest to [target] on the curves of [functions], or
  /// null when none is within [tolerance].
  static PlotTrace? nearest({
    required List<PlotFunction> functions,
    required Offset target,
    required double tolerance,
  }) {
    PlotTrace? nearest;
    var shortest = tolerance;

    for (final function in functions.where((value) => value.isDrawn)) {
      for (var step = -_steps; step <= _steps; step++) {
        final x = target.dx + tolerance * step / _steps;
        final y = function.evaluator?.evaluate(x) ?? double.nan;
        final position = Offset(x, y);
        final distance = (position - target).distance;

        if (distance < shortest) {
          shortest = distance;
          nearest = PlotTrace(
            functionId: function.id,
            colorIndex: function.colorIndex,
            position: position,
          );
        }
      }
    }

    return nearest;
  }

  @override
  List<Object?> get props => [functionId, colorIndex, position];
}
