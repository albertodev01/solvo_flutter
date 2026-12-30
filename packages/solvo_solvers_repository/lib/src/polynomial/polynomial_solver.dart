import 'dart:math' as math;

import 'package:equations/equations.dart' show Algebraic, Complex;
import 'package:solvo_solvers_repository/src/common/complex_extension.dart';
import 'package:solvo_solvers_repository/src/common/plane_bounds.dart';
import 'package:solvo_solvers_repository/src/polynomial/polynomial_plot.dart';
import 'package:solvo_solvers_repository/src/polynomial/polynomial_root.dart';
import 'package:solvo_solvers_repository/src/polynomial/polynomial_solution.dart';

/// {@template polynomial_solver}
/// Solves polynomial equations with the `equations` package, and removes the
/// rounding errors that would be visible in the results.
/// {@endtemplate}
class PolynomialSolver {
  /// {@macro polynomial_solver}
  const new();

  /// A part of a root this small, compared to the whole root, is noise.
  static const _noise = 1e-10;

  /// How close two roots must be, relative to their size, to check whether
  /// they are a single repeated root. The more times it is repeated, the less
  /// accurate the solver is.
  static const _closeRoots = 3e-2;

  /// The largest imaginary part of a turning point, relative to its size, that
  /// is a rounding error.
  static const _turningPointNoise = 1e-3;

  /// How close to zero a polynomial must be at one of its roots, relative to
  /// the size of its terms. With extreme coefficients, the solver can return
  /// values that are not roots at all.
  static const _rootTolerance = 1e-6;

  /// Like [_rootTolerance], but for the more accurate value of a repeated
  /// root. It is just above the rounding errors: with a larger one, some of the
  /// roots that are close but different, such as 1.798, 1.799 and 1.8, would be
  /// joined.
  static const _repeatedRootTolerance = 1e-14;

  /// How many steps make a repeated root accurate. Each one doubles the digits
  /// that are right.
  static const _refineSteps = 5;

  /// The empty space around the points of interest of a plot, relative to the
  /// distance between them.
  static const _plotMargin = 0.3;

  /// Solves the equation with the given [coefficients], from the highest
  /// degree. The first one can't be zero and there must be at least two.
  ///
  /// Returns null when the coefficients are so large or so small that the
  /// roots can't be computed.
  PolynomialSolution? solve(List<Complex> coefficients) {
    final polynomial = Algebraic.from(coefficients);
    final values = _rootsOf(coefficients);
    if (!values.every((root) => _isRoot(coefficients, root, _rootTolerance))) {
      return null;
    }

    final roots = _numbered(_mergeRepeated(coefficients, values));

    return PolynomialSolution(
      coefficients: coefficients,
      roots: roots,
      derivative: _derivativeOf(coefficients),
      discriminant: _discriminantOf(polynomial, roots),
      plot: polynomial.isRealEquation ? _plotOf(coefficients, roots) : null,
    );
  }

  /// The roots of the equation, repeated ones included.
  ///
  /// When the last coefficients are zero, so are as many roots. Leaving them
  /// to the solver would give values that are only close to zero.
  List<Complex> _rootsOf(List<Complex> coefficients) {
    final last = coefficients.lastIndexWhere((value) => !value.isZero);
    final others = Algebraic.from(coefficients.sublist(0, last + 1));

    return [
      ...others.solutions().map(_withoutNoise),
      ...List.filled(coefficients.length - 1 - last, const Complex.zero()),
    ];
  }

  bool _isFinite(Complex value) {
    return value.real.isFinite && value.imaginary.isFinite;
  }

  /// Removes the part of [value] that is tiny compared to the other one.
  Complex _withoutNoise(Complex value) {
    return value.withoutNoise(value.abs() * _noise);
  }

  /// Joins the roots that are one repeated root, which the solver returns as
  /// several values that are slightly different.
  List<(Complex, int)> _mergeRepeated(
    List<Complex> coefficients,
    List<Complex> values,
  ) {
    final merged = <(Complex, int)>[];
    var others = values;
    while (others.isNotEmpty) {
      final first = others.first;
      others = [...others]
        ..sort((a, b) => (a - first).abs().compareTo((b - first).abs()));

      final root = _repeatedRootOf(coefficients, others) ?? (first, 1);
      merged.add(root);
      others = others.sublist(root.$2);
    }

    return merged;
  }

  /// The repeated root that the first of [values] belongs to, and how many
  /// times it is there, or null when it isn't repeated.
  ///
  /// The [values] are sorted by their distance from the first one. The largest
  /// group comes first, because a part of it can also look like a root that is
  /// repeated fewer times.
  (Complex, int)? _repeatedRootOf(
    List<Complex> coefficients,
    List<Complex> values,
  ) {
    final close = values
        .takeWhile((value) => _areClose(value, values.first))
        .toList();

    for (var times = close.length; times > 1; times--) {
      final sum = close.take(times).reduce((sum, value) => sum + value);
      final root = _withoutNoise(
        _refine(
          coefficients,
          sum / Complex.fromReal(times.toDouble()),
          times,
        ),
      );
      if (_areClose(root, values.first) &&
          _isRepeatedRoot(coefficients, root, times)) {
        return (root, times);
      }
    }

    return null;
  }

  /// Makes [value], which is close to a root repeated [times] times, more
  /// accurate.
  ///
  /// The root is also a root of the derivatives, and the last one where it is
  /// has it only once. There, unlike in the polynomial, Newton's method is fast
  /// and precise. The result isn't finite when the slope is zero, which never
  /// happens at a root repeated exactly [times] times.
  Complex _refine(List<Complex> coefficients, Complex value, int times) {
    var function = coefficients;
    for (var i = 1; i < times; i++) {
      function = _derivativeOf(function);
    }
    final slope = _derivativeOf(function);

    var result = value;
    for (var i = 0; i < _refineSteps; i++) {
      result -= _evaluate(function, result) / _evaluate(slope, result);
    }

    return result;
  }

  Complex _evaluate(List<Complex> coefficients, Complex value) {
    return coefficients.fold(
      const Complex.zero(),
      (result, coefficient) => result * value + coefficient,
    );
  }

  bool _areClose(Complex a, Complex b) {
    return (a - b).abs() <= _closeRoots * math.max(a.abs(), b.abs());
  }

  /// Whether [value] is a root [times] times: the polynomial and its first
  /// `times - 1` derivatives must all be zero there.
  bool _isRepeatedRoot(List<Complex> coefficients, Complex value, int times) {
    var current = coefficients;

    for (var i = 0; i < times; i++) {
      if (!_isRoot(current, value, _repeatedRootTolerance)) {
        return false;
      }
      current = _derivativeOf(current);
    }

    return true;
  }

  bool _isRoot(List<Complex> coefficients, Complex value, double tolerance) {
    final size = coefficients.fold<double>(
      0,
      (size, coefficient) => size * value.abs() + coefficient.abs(),
    );

    return size.isFinite &&
        _evaluate(coefficients, value).abs() <= size * tolerance;
  }

  /// Sorts the roots and gives each one its position.
  List<PolynomialRoot> _numbered(List<(Complex, int)> roots) {
    final sorted = [...roots]..sort((a, b) => _compare(a.$1, b.$1));
    var index = 1;

    return sorted.map((root) {
      final (value, multiplicity) = root;
      final position = index;
      index += multiplicity;

      return PolynomialRoot(
        value: value,
        index: position,
        multiplicity: multiplicity,
      );
    }).toList();
  }

  /// Real roots come first, in ascending order. The others are sorted by real
  /// part, then with the positive imaginary part first.
  int _compare(Complex a, Complex b) {
    if ((a.imaginary == 0) != (b.imaginary == 0)) {
      return a.imaginary == 0 ? -1 : 1;
    }

    // The real parts of two conjugate roots can differ by a rounding error.
    final difference = a.real - b.real;
    final isSame = difference.abs() <= _noise * math.max(a.abs(), b.abs());
    return isSame
        ? b.imaginary.compareTo(a.imaginary)
        : a.real.compareTo(b.real);
  }

  List<Complex> _derivativeOf(List<Complex> coefficients) {
    final degree = coefficients.length - 1;

    return List.generate(
      degree,
      (index) =>
          coefficients[index] * Complex.fromReal((degree - index).toDouble()),
    );
  }

  Complex? _discriminantOf(Algebraic polynomial, List<PolynomialRoot> roots) {
    if (polynomial.degree < 2) {
      return null;
    }

    if (roots.any((root) => root.multiplicity > 1)) {
      return const Complex.zero();
    }

    final value = _withoutNoise(polynomial.discriminant());
    return _isFinite(value) ? value : null;
  }

  PolynomialPlot? _plotOf(
    List<Complex> coefficients,
    List<PolynomialRoot> roots,
  ) {
    final realRoots = roots.where((root) => root.isReal).toList();
    final plot = PolynomialPlot(
      coefficients: coefficients.map((value) => value.real).toList(),
      roots: realRoots,
      bounds: const PlaneBounds(left: 0, right: 0, bottom: 0, top: 0),
    );
    final bounds = _boundsOf(plot, [
      ...realRoots.map((root) => root.value.real),
      ..._turningPointsOf(coefficients),
    ]);

    return bounds.isFinite
        ? PolynomialPlot(
            coefficients: plot.coefficients,
            roots: realRoots,
            bounds: bounds,
          )
        : null;
  }

  /// The x of the peaks and valleys, where the derivative is zero.
  Iterable<double> _turningPointsOf(List<Complex> coefficients) {
    if (coefficients.length < 3) {
      return const [];
    }

    return Algebraic.from(_derivativeOf(coefficients))
        .solutions()
        .where(
          (value) => value.imaginary.abs() <= _turningPointNoise * value.abs(),
        )
        .map((value) => value.real);
  }

  PlaneBounds _boundsOf(PolynomialPlot plot, List<double> points) {
    final left = points.reduce(math.min);
    final right = points.reduce(math.max);
    final marginX = left == right
        ? math.max<double>(left.abs() / 2, 1)
        : (right - left) * _plotMargin;

    var values = [0.0, ...points.map(plot.evaluate)];
    var height = values.reduce(math.max) - values.reduce(math.min);
    final scale = plot.evaluate(right + marginX).abs();
    if (height <= scale * _noise) {
      // Every point is on the x axis: use the ends of the curve instead.
      values = [
        0,
        plot.evaluate(left - marginX),
        plot.evaluate(right + marginX),
      ];
      height = values.reduce(math.max) - values.reduce(math.min);
    }

    return PlaneBounds(
      left: left - marginX,
      right: right + marginX,
      bottom: values.reduce(math.min) - height * _plotMargin,
      top: values.reduce(math.max) + height * _plotMargin,
    );
  }
}
