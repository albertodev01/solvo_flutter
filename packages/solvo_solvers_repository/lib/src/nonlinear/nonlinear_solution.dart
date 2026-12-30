import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:solvo_solvers_repository/src/common/double_extension.dart';
import 'package:solvo_solvers_repository/src/common/plane_bounds.dart';
import 'package:solvo_solvers_repository/src/common/plane_point.dart';
import 'package:solvo_solvers_repository/src/nonlinear/nonlinear_equation.dart';
import 'package:solvo_solvers_repository/src/nonlinear/root_failure.dart';
import 'package:solvo_solvers_repository/src/nonlinear/root_guess.dart';

/// {@template nonlinear_solution}
/// What a method found for a [NonlinearEquation]: either a [root], or the
/// [failure] that explains why there isn't one.
/// {@endtemplate}
class NonlinearSolution extends Equatable {
  /// {@macro nonlinear_solution}
  const new({
    required this.equation,
    required this.startPoints,
    this.guesses = const [],
    this.steps = 0,
    this.root,
    this.failure,
    this.convergence = double.nan,
    this.efficiency = double.nan,
  }) : assert(
         (root == null) != (failure == null),
         'there must be either a root or a failure',
       );

  /// How many digits the root and the guesses are rounded to. There are more
  /// than in other tools, because the last guesses are often very close, but
  /// not more than the default tolerance can give.
  static const _digits = 10;

  /// How many digits the other values are rounded to.
  static const _shortDigits = 3;

  /// The farthest from the root that a starting point can be on the graph.
  /// Those that are farther would make everything else too small to see.
  static const _maxDistance = 50.0;

  /// {@macro nonlinear_equation}
  final NonlinearEquation equation;

  /// The points of the curve where the method started. The y value isn't
  /// finite where the function is undefined.
  final List<PlanePoint> startPoints;

  /// The guesses in order, after the starting points unless they are the ends
  /// of an interval.
  ///
  /// When the method stopped because of an error, there are none.
  final List<RootGuess> guesses;

  /// How many steps the method made.
  final int steps;

  /// Where the function is zero, or null when the method didn't find it.
  final double? root;

  /// {@macro root_failure}
  ///
  /// It is null when there is a [root].
  final RootFailure? failure;

  /// The order of convergence estimated from the last guesses, or a value that
  /// isn't finite when there are too few.
  final double convergence;

  /// The efficiency index, or a value that isn't finite when there are too few
  /// guesses.
  final double efficiency;

  /// The root, such as `0.7390851332`.
  String get rootText => root?.format(digits: _digits) ?? missingValue;

  /// The root where space is tight, such as `0.739085`.
  String get shortRootText => root?.format() ?? missingValue;

  /// The [convergence], such as `1.62`.
  String get convergenceText => _formatEstimate(convergence);

  /// The [efficiency], such as `1.19`.
  String get efficiencyText => _formatEstimate(efficiency);

  /// The part of the plane with the starting points, the root and the x axis.
  PlaneBounds get bounds {
    final center = root ?? equation.starts.first;
    final xs = [
      center,
      ...equation.starts.map(
        (x) => x.clamp(center - _maxDistance, center + _maxDistance),
      ),
    ];
    final ys = [
      0.0,
      ...startPoints.map((point) => point.y).where((y) => y.isFinite),
    ];

    return PlaneBounds(
      left: xs.reduce(math.min),
      right: xs.reduce(math.max),
      bottom: ys.reduce(math.min),
      top: ys.reduce(math.max),
    );
  }

  /// The x value of [guess], such as `0.7345361689`.
  static String formatX(RootGuess guess) => guess.x.format(digits: _digits);

  /// The y value of [guess], such as `-7.68×10⁻⁶`.
  static String formatY(RootGuess guess) {
    return guess.y.format(digits: _shortDigits);
  }

  static String _formatEstimate(double value) {
    return value.isFinite ? value.format(digits: _shortDigits) : missingValue;
  }

  @override
  List<Object?> get props => [
    equation,
    startPoints,
    guesses,
    steps,
    root,
    failure,
    convergence,
    efficiency,
  ];
}
