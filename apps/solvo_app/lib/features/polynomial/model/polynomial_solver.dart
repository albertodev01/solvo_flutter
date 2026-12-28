import 'dart:math' as math;
import 'dart:ui' show Rect;

import 'package:equations/equations.dart' show Algebraic, Complex;
import 'package:solvo_app/features/app/extensions/complex_extension.dart';
import 'package:solvo_app/features/app/extensions/double_extension.dart';
import 'package:solvo_app/features/polynomial/formatter/polynomial_formatter.dart';
import 'package:solvo_app/features/polynomial/model/polynomial_plot.dart';
import 'package:solvo_app/features/polynomial/model/polynomial_root.dart';
import 'package:solvo_app/features/polynomial/model/polynomial_solution.dart';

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
  /// they are a single repeated root.
  static const _closeRoots = 1e-3;

  /// How close to zero a polynomial must be at one of its roots, relative to
  /// the size of its terms. With extreme coefficients, the solver can return
  /// values that are not roots at all.
  static const _rootTolerance = 1e-6;

  /// Like [_rootTolerance], but for the more accurate value of a repeated
  /// root.
  static const _repeatedRootTolerance = 1e-11;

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

    final isReal = polynomial.isRealEquation;
    final roots = _numbered(_mergeRepeated(coefficients, values));

    return PolynomialSolution(
      equation: '${formatPolynomial(coefficients)} = 0',
      roots: roots,
      derivative: formatPolynomial(_derivativeOf(coefficients)),
      factors: formatFactors(
        leading: coefficients.first,
        roots: roots,
        isReal: isReal,
      ),
      discriminant: _discriminantOf(polynomial, roots),
      plot: isReal ? _plotOf(coefficients, roots) : null,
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

  Complex _withoutNoise(Complex value) {
    final limit = value.abs() * _noise;

    return Complex(
      value.real.abs() <= limit ? 0 : value.real,
      value.imaginary.abs() <= limit ? 0 : value.imaginary,
    );
  }

  /// Groups the roots that are one repeated root, which the solver returns as
  /// several values that are slightly different.
  List<(Complex, int)> _mergeRepeated(
    List<Complex> coefficients,
    List<Complex> values,
  ) {
    final groups = <List<Complex>>[];
    for (final value in values) {
      final group = groups.where(
        (group) => group.any((other) => _areClose(value, other)),
      );
      if (group.isEmpty) {
        groups.add([value]);
      } else {
        group.first.add(value);
      }
    }

    return groups.expand((group) {
      final sum = group.reduce((sum, value) => sum + value);
      final middle = _withoutNoise(
        sum / Complex.fromReal(group.length.toDouble()),
      );

      return _isRepeatedRoot(coefficients, middle, group.length)
          ? [(middle, group.length)]
          : group.map((value) => (value, 1));
    }).toList();
  }

  bool _areClose(Complex a, Complex b) {
    return (a - b).abs() <= _closeRoots * math.max(a.abs(), b.abs());
  }

  /// Whether [value] is a root [times] times: the polynomial and its first
  /// `times - 1` derivatives must all be zero there.
  bool _isRepeatedRoot(List<Complex> coefficients, Complex value, int times) {
    var current = coefficients;

    for (var i = 0; i < times && times > 1; i++) {
      if (!_isRoot(current, value, _repeatedRootTolerance)) {
        return false;
      }
      current = _derivativeOf(current);
    }

    return true;
  }

  bool _isRoot(List<Complex> coefficients, Complex value, double tolerance) {
    var result = const Complex.zero();
    var size = 0.0;
    for (final coefficient in coefficients) {
      result = result * value + coefficient;
      size = size * value.abs() + coefficient.abs();
    }

    return size.isFinite && result.abs() <= size * tolerance;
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

  String? _discriminantOf(Algebraic polynomial, List<PolynomialRoot> roots) {
    if (polynomial.degree < 2) {
      return null;
    }

    if (roots.any((root) => root.multiplicity > 1)) {
      return '0';
    }

    final value = _withoutNoise(polynomial.discriminant());
    return _isFinite(value) ? value.format() : missingValue;
  }

  PolynomialPlot? _plotOf(
    List<Complex> coefficients,
    List<PolynomialRoot> roots,
  ) {
    final realRoots = roots.where((root) => root.isReal).toList();
    final plot = PolynomialPlot(
      coefficients: coefficients.map((value) => value.real).toList(),
      roots: realRoots,
      bounds: Rect.zero,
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
          (value) => value.imaginary.abs() <= _closeRoots * value.abs(),
        )
        .map((value) => value.real);
  }

  Rect _boundsOf(PolynomialPlot plot, List<double> points) {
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

    return Rect.fromLTRB(
      left - marginX,
      values.reduce(math.min) - height * _plotMargin,
      right + marginX,
      values.reduce(math.max) + height * _plotMargin,
    );
  }
}
