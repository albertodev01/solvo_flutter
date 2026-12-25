import 'dart:ui' show Rect;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/app/extensions/double_extension.dart';
import 'package:solvo_app/features/integral/model/definite_integral.dart';
import 'package:solvo_app/features/integral/model/integration_rule.dart';

/// {@template integral_solution}
/// The value of an integral according to every [IntegrationRule].
/// {@endtemplate}
class IntegralSolution extends Equatable {
  /// {@macro integral_solution}
  const new({
    required this.integral,
    required this.intervals,
    required this.values,
    required this.noise,
    required this.bounds,
  });

  /// How many digits the values are rounded to. There are more than in other
  /// tools, because the rules often differ only in the last ones.
  static const _digits = 11;

  /// How many digits the gaps are rounded to.
  static const _gapDigits = 3;

  /// Shown in place of a number that doesn't exist.
  static const _missing = '—';

  /// {@macro definite_integral}
  final DefiniteIntegral integral;

  /// How many intervals the rules used, except for the adaptive one.
  final int intervals;

  /// The result of each rule, without those that didn't find a finite one.
  final Map<IntegrationRule, double> values;

  /// The size of the rounding errors: smaller differences mean nothing.
  final double noise;

  /// The part of the plane with the curve, from the lower to the upper bound,
  /// and the x axis. Its `top` is the smallest y value.
  final Rect bounds;

  /// Whether the results can be trusted.
  ///
  /// The adaptive rule is the only one that notices when the function isn't
  /// finite. The others may still return a number, which is then wrong.
  bool get isReliable => values.containsKey(IntegrationRule.adaptive);

  /// The value found by [rule], such as `3.1415942768`.
  String valueOf(IntegrationRule rule) {
    return values[rule]?.format(digits: _digits) ?? _missing;
  }

  /// The value found by [rule] as an approximation, such as `≈ 3.1415942768`.
  String resultOf(IntegrationRule rule) {
    return values.containsKey(rule) ? '≈ ${valueOf(rule)}' : _missing;
  }

  /// How much the value of [rule] is above or below the one of [reference],
  /// such as `+0.00126`.
  String gapOf(IntegrationRule rule, {required IntegrationRule reference}) {
    final value = values[rule];
    final referenceValue = values[reference];
    if (rule == reference || value == null || referenceValue == null) {
      return _missing;
    }

    final gap = value - referenceValue;
    if (gap.abs() <= noise) {
      return '0';
    }
    return '${gap > 0 ? '+' : ''}${gap.format(digits: _gapDigits)}';
  }

  @override
  List<Object?> get props => [integral, intervals, values, noise, bounds];
}
