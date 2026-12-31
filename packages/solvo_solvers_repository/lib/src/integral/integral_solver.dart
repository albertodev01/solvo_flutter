import 'dart:math' as math;

import 'package:equations/equations.dart'
    show
        AdaptiveQuadrature,
        MidpointRule,
        NumericalIntegration,
        NumericalIntegrationException,
        SimpsonRule,
        TrapezoidalRule;
import 'package:solvo_solvers_repository/src/common/plane_bounds.dart';
import 'package:solvo_solvers_repository/src/integral/definite_integral.dart';
import 'package:solvo_solvers_repository/src/integral/integral_solution.dart';
import 'package:solvo_solvers_repository/src/integral/integration_rule.dart';

/// {@template integral_solver}
/// Calculates integrals with every [IntegrationRule].
/// {@endtemplate}
class IntegralSolver {
  /// {@macro integral_solver}
  const new();

  /// How many parts the interval is split into to look at the function before
  /// integrating it.
  static const _sampleCount = 2048;

  /// How many times the adaptive rule can evaluate the function before it is
  /// skipped.
  ///
  /// The rule follows every oscillation, however many there are: `sin(x)` up
  /// to `1e7` would freeze the application and use up its memory.
  static const _maxEvaluations = 100000;

  /// The rounding error of an integral, relative to the area it covers.
  static const _precision = 1e-14;

  /// How far the adaptive rule can be from the estimate of the samples,
  /// relative to the area, before it isn't trusted.
  ///
  /// It is large because the estimate is rough. When the rule misses the only
  /// part of the interval where the function isn't zero, as it can do with
  /// `e^(-x^2)` from -1000 to 1000, the distance is the whole area.
  static const _maxEstimateGap = 0.5;

  /// How far a rule can be from the adaptive one, relative to the area, before
  /// it isn't accurate enough.
  static const _maxRuleGap = 0.01;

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
    final values = {
      ..._fixedRules(integral, intervals, noise),
      IntegrationRule.adaptive: ?_adaptive(integral, noise),
    };

    return IntegralSolution(
      integral: integral,
      intervals: intervals,
      values: values,
      reliableRules: _reliableRules(
        values,
        samples: samples,
        width: width,
      ),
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

  /// The rules of [values] that can be trusted.
  ///
  /// The adaptive rule is the most accurate and the only one that notices when
  /// the function isn't finite, so the others are compared with it. It can
  /// still miss a narrow peak, so it is first compared with the [samples].
  ///
  /// The distances are relative to the area between the curve and the x axis,
  /// because the integral can be zero.
  Set<IntegrationRule> _reliableRules(
    Map<IntegrationRule, double> values, {
    required List<double> samples,
    required double width,
  }) {
    final adaptive = values[IntegrationRule.adaptive];
    if (adaptive == null) {
      return const {};
    }

    final sampleWidth = width / samples.length;
    final estimate = samples.fold<double>(
      0,
      (sum, value) => sum + value * sampleWidth,
    );
    final area = samples.fold<double>(
      0,
      (sum, value) => sum + (value * sampleWidth).abs(),
    );
    if ((adaptive - estimate).abs() > area * _maxEstimateGap) {
      return const {};
    }

    final tolerance = area * _maxRuleGap;
    return values.keys
        .where((rule) => (values[rule]! - adaptive).abs() <= tolerance)
        .toSet();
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
          maxEvaluations: _maxEvaluations,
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
}
