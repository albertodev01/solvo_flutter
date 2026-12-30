import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:equations/equations.dart' show Complex;
import 'package:solvo_solvers_repository/src/common/complex_extension.dart';
import 'package:solvo_solvers_repository/src/common/double_extension.dart';

/// {@template iteration_step}
/// The values of the unknowns after a step of an iterative method.
/// {@endtemplate}
class IterationStep extends Equatable {
  /// {@macro iteration_step}
  const new({
    required this.values,
    this.change,
  });

  /// How many digits [change] is rounded to: only its size matters.
  static const _changeDigits = 2;

  /// The value of each unknown.
  final List<Complex> values;

  /// The largest difference from the values of the previous step, or null for
  /// the starting values.
  final double? change;

  /// The [values], rounded to [digits].
  ///
  /// The real or the imaginary part is left out when it is too small to change
  /// the digits of the other one. While the values get closer to a real number,
  /// it would only make the text longer: `1-2.3×10⁻¹¹i`.
  List<String> formatValues({int digits = resultDigits}) {
    final precision = math.pow(10, -digits);

    return values.map((value) {
      return value
          .withoutNoise(value.abs() * precision)
          .format(digits: digits, compact: true);
    }).toList();
  }

  /// The [change], formatted.
  String get changeText {
    return change?.format(digits: _changeDigits) ?? missingValue;
  }

  @override
  List<Object?> get props => [values, change];
}
