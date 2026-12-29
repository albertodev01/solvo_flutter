import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/app/extensions/double_extension.dart';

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
  final List<double> values;

  /// The largest difference from the values of the previous step, or null for
  /// the starting values.
  final double? change;

  /// The [values], rounded to [digits].
  List<String> formatValues({int digits = resultDigits}) {
    return values.map((value) => value.format(digits: digits)).toList();
  }

  /// The [change], formatted.
  String get changeText {
    return change?.format(digits: _changeDigits) ?? missingValue;
  }

  @override
  List<Object?> get props => [values, change];
}
