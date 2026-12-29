import 'dart:math' as math;

import 'package:equations/equations.dart'
    show
        AdaptiveQuadrature,
        MidpointRule,
        NumericalIntegration,
        NumericalIntegrationException,
        SimpsonRule,
        TrapezoidalRule;
import 'package:solvo_solvers_repository/common/plane_bounds.dart';
import 'package:solvo_solvers_repository/integral/definite_integral.dart';
import 'package:solvo_solvers_repository/integral/integral_solution.dart';
import 'package:solvo_solvers_repository/integral/integration_rule.dart';

/// {@template integral_solver}
/// Calculates integrals with every [IntegrationRule].
/// {@endtemplate}
class IntegralSolver {
  /// {@macro integral_solver}
  const new();

  /// How many parts the interval is split into to look at the function before
  /// integrating it.
  static const _sampleCount = 2048;

  /// How many times the curve can go from rising to falling, or back, before
  /// the adaptive rule is skipped.
  ///
  /// The rule follows every oscillation, however many there are: `sin(x)` up
  /// to `1e7` would freeze the application and use up its memory.
  static const _maxTurningPoints = 1000;

  /// The rounding error of an integral, relative to the area it covers.
  static const _precision = 1e-14;

  /// Calculates [integral] with the given number of [intervals], which must be
  /// positive and even.
  IntegralSolution solve(DefiniteIntegral integral, {required int intervals}) {
    final DefiniteIntegral(:evaluator, :lower, :upper) = integral;
    final width = upper - lower;
    final samples = _positions(lower, width)
        .followedBy([upper])
        .map(evaluator.evaluate)
        .where((value) => value.isFinite)
        .toList();

    final smallest = samples.fold<double>(0, math.min);
    final largest = samples.fold<double>(0, math.max);
    final size = math.max(largest, -smallest);
    final noise = size * width.abs() * _precision;

    final canAdapt = _turningPoints(samples, size) <= _maxTurningPoints;
    final adaptive = canAdapt ? _adaptive(integral, noise) : null;

    return IntegralSolution(
      integral: integral,
      intervals: intervals,
      values: {
        ..._fixedRules(integral, intervals, noise),
        IntegrationRule.adaptive: ?adaptive,
      },
      noise: noise,
      bounds: PlaneBounds(
        left: math.min(lower, upper),
        right: math.max(lower, upper),
        bottom: smallest,
        top: largest,
      ),
    );
  }

  /// Where to look at the function: at [lower], and then once in each part of
  /// the interval.
  ///
  /// The distance between them is irregular. With a regular one, a function
  /// that oscillates very quickly could look like a slow one.
  List<double> _positions(double lower, double width) {
    final random = math.Random(0);

    return [
      lower,
      ...List.generate(
        _sampleCount,
        (index) => lower + width * (index + random.nextDouble()) / _sampleCount,
      ),
    ];
  }

  Map<IntegrationRule, double> _fixedRules(
    DefiniteIntegral integral,
    int intervals,
    double noise,
  ) {
    final function = integral.evaluator.expression;
    final DefiniteIntegral(:lower, :upper) = integral;

    return {
      IntegrationRule.simpson: ?_finite(
        SimpsonRule(
          function: function,
          lowerBound: lower,
          upperBound: upper,
          intervals: intervals,
        ),
        noise,
      ),
      IntegrationRule.midpoint: ?_finite(
        MidpointRule(
          function: function,
          lowerBound: lower,
          upperBound: upper,
          intervals: intervals,
        ),
        noise,
      ),
      IntegrationRule.trapezoid: ?_finite(
        TrapezoidalRule(
          function: function,
          lowerBound: lower,
          upperBound: upper,
          intervals: intervals,
        ),
        noise,
      ),
    };
  }

  double? _adaptive(DefiniteIntegral integral, double noise) {
    try {
      return _finite(
        AdaptiveQuadrature(
          function: integral.evaluator.expression,
          lowerBound: integral.lower,
          upperBound: integral.upper,
        ),
        noise,
      );
    } on NumericalIntegrationException {
      return null;
    }
  }

  /// The result of [integration], or null when it isn't finite.
  ///
  /// What is only a rounding error becomes zero, as in `sin(x)` from 0 to 2π.
  double? _finite(NumericalIntegration integration, double noise) {
    final result = integration.integrate().result;
    if (!result.isFinite) {
      return null;
    }
    return result.abs() <= noise ? 0 : result;
  }

  /// Counts how many times [samples] go from rising to falling, or back.
  ///
  /// Changes that are tiny compared to [size] are rounding errors.
  int _turningPoints(List<double> samples, double size) {
    var count = 0;
    var direction = 0.0;

    for (var i = 1; i < samples.length; i++) {
      final change = samples[i] - samples[i - 1];
      if (change.abs() <= size * _precision) {
        continue;
      }
      if (change.sign == -direction) {
        count++;
      }
      direction = change.sign;
    }

    return count;
  }
}
