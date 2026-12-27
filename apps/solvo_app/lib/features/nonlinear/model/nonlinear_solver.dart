import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:equations/equations.dart'
    show
        Bisection,
        Brent,
        Chords,
        Newton,
        NonLinear,
        NonlinearException,
        RegulaFalsi,
        Ridders,
        Secant,
        Steffensen;
import 'package:solvo_app/features/nonlinear/model/nonlinear_equation.dart';
import 'package:solvo_app/features/nonlinear/model/nonlinear_solution.dart';
import 'package:solvo_app/features/nonlinear/model/root_failure.dart';
import 'package:solvo_app/features/nonlinear/model/root_guess.dart';
import 'package:solvo_app/features/nonlinear/model/root_method.dart';

/// {@template nonlinear_solver}
/// Finds a root of a function with any [RootMethod].
///
/// The `equations` package returns the last guess even when it isn't a root,
/// so this also checks that the method converged, and that it did so to a point
/// where the function is zero.
/// {@endtemplate}
class NonlinearSolver {
  /// {@macro nonlinear_solver}
  const new();

  /// Where to look at the function around a root, as fractions of the largest
  /// distance. They are irregular because a function that oscillates could be
  /// zero at regular distances.
  static const _nearbyFractions = [1.0, 0.37, 0.11];

  /// How large the function can be at a root, relative to the points nearby.
  static const _maxRatio = 0.1;

  /// Finds a root of [equation], or why there isn't one.
  NonlinearSolution solve(NonlinearEquation equation) {
    final NonlinearEquation(:evaluator, :method, :starts, :maxSteps) = equation;
    final startPoints = starts
        .map((x) => Offset(x, evaluator.evaluate(x)))
        .toList();

    NonlinearSolution failWith(RootFailure failure) {
      return NonlinearSolution(
        equation: equation,
        startPoints: startPoints,
        failure: failure,
      );
    }

    final exact = startPoints.where((point) => point.dy == 0).firstOrNull;
    if (exact != null) {
      return NonlinearSolution(
        equation: equation,
        startPoints: startPoints,
        guesses: [(index: 0, x: exact.dx, y: 0)],
        root: exact.dx,
      );
    }

    if (startPoints.any((point) => !point.dy.isFinite)) {
      return failWith(RootFailure.stopped);
    }
    if (method.needsInterval &&
        startPoints.first.dy.sign == startPoints.last.dy.sign) {
      return failWith(RootFailure.sameSign);
    }

    // The package doesn't tell whether the method converged. With one more
    // step than allowed, it did unless it used that step too.
    final List<double> values;
    final double convergence;
    final double efficiency;
    try {
      (guesses: values, :convergence, :efficiency) = _methodOf(
        equation,
        maxSteps: maxSteps + 1,
      ).solve();
    } on NonlinearException {
      return failWith(RootFailure.stopped);
    }

    // Bisection has no guesses in an interval smaller than the tolerance.
    final steps = values.isEmpty
        ? [(starts.first + starts.last) / 2]
        : values.take(maxSteps).toList();
    final failure = values.length > maxSteps
        ? RootFailure.outOfSteps
        : _isRoot(equation, steps.last)
        ? null
        : RootFailure.notZero;
    final isSolved = failure == null;

    return NonlinearSolution(
      equation: equation,
      startPoints: startPoints,
      guesses: _guessesOf(equation, steps),
      steps: steps.length,
      root: isSolved ? _withoutNoise(equation, steps.last) : null,
      failure: failure,
      convergence: isSolved ? convergence : double.nan,
      efficiency: isSolved ? efficiency : double.nan,
    );
  }

  static NonLinear _methodOf(
    NonlinearEquation equation, {
    required int maxSteps,
  }) {
    final NonlinearEquation(:evaluator, :starts, :tolerance) = equation;
    final function = evaluator.expression;
    final first = starts.first;
    final last = starts.last;

    return switch (equation.method) {
      RootMethod.newton => Newton(
        function: function,
        x0: first,
        tolerance: tolerance,
        maxSteps: maxSteps,
      ),
      RootMethod.secant => Secant(
        function: function,
        a: first,
        b: last,
        tolerance: tolerance,
        maxSteps: maxSteps,
      ),
      RootMethod.steffensen => Steffensen(
        function: function,
        x0: first,
        tolerance: tolerance,
        maxSteps: maxSteps,
      ),
      RootMethod.bisection => Bisection(
        function: function,
        a: first,
        b: last,
        tolerance: tolerance,
        maxSteps: maxSteps,
      ),
      RootMethod.brent => Brent(
        function: function,
        a: first,
        b: last,
        tolerance: tolerance,
        maxSteps: maxSteps,
      ),
      RootMethod.regulaFalsi => RegulaFalsi(
        function: function,
        a: first,
        b: last,
        tolerance: tolerance,
        maxSteps: maxSteps,
      ),
      RootMethod.chords => Chords(
        function: function,
        a: first,
        b: last,
        tolerance: tolerance,
        maxSteps: maxSteps,
      ),
      RootMethod.ridders => Ridders(
        function: function,
        a: first,
        b: last,
        tolerance: tolerance,
        maxSteps: maxSteps,
      ),
    };
  }

  /// The rows of the table. The ends of an interval aren't part of the
  /// sequence, unlike the other starting points.
  static List<RootGuess> _guessesOf(
    NonlinearEquation equation,
    List<double> steps,
  ) {
    final hasStarts = !equation.method.needsInterval;
    final firstIndex = hasStarts ? 0 : 1;

    return [if (hasStarts) ...equation.starts, ...steps].indexed.map((entry) {
      final (position, x) = entry;
      return (
        index: position + firstIndex,
        x: x,
        y: equation.evaluator.evaluate(x),
      );
    }).toList();
  }

  /// Whether the function is zero at [x], except for the precision of the
  /// method.
  ///
  /// Where the function jumps or goes to infinity, the guesses can converge as
  /// they do for a root. There, unlike near a root, the function isn't much
  /// smaller than at the points nearby.
  static bool _isRoot(NonlinearEquation equation, double x) {
    final NonlinearEquation(:evaluator, :tolerance) = equation;
    final size = evaluator.evaluate(x).abs();
    if (size <= tolerance) {
      return true;
    }

    final distance = math.max(1e-3 * math.max(1, x.abs()), 1e3 * tolerance);
    final nearby = _nearbyFractions
        .expand((part) => [x - part * distance, x + part * distance])
        .map((position) => evaluator.evaluate(position).abs())
        .where((value) => value.isFinite)
        .fold<double>(0, math.max);

    return size <= nearby * _maxRatio;
  }

  /// Replaces a [root] that is almost zero, such as `2.9e-11` for `sin(x)`,
  /// with zero when that is at least as good.
  static double _withoutNoise(NonlinearEquation equation, double root) {
    final NonlinearEquation(:evaluator, :tolerance) = equation;
    final isBetter =
        root.abs() <= tolerance &&
        evaluator.evaluate(0).abs() <= evaluator.evaluate(root).abs();

    return isBetter ? 0 : root;
  }
}
