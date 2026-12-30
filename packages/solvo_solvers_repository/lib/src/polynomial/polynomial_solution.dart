import 'package:equatable/equatable.dart';
import 'package:equations/equations.dart' show Complex;
import 'package:solvo_solvers_repository/src/common/complex_extension.dart';
import 'package:solvo_solvers_repository/src/common/double_extension.dart';
import 'package:solvo_solvers_repository/src/polynomial/polynomial_formatter.dart';
import 'package:solvo_solvers_repository/src/polynomial/polynomial_plot.dart';
import 'package:solvo_solvers_repository/src/polynomial/polynomial_root.dart';

/// {@template polynomial_solution}
/// A solved equation, with its roots and its properties.
///
/// The values aren't rounded, while the texts that show them are.
/// {@endtemplate}
class PolynomialSolution extends Equatable {
  /// {@macro polynomial_solution}
  const new({
    required this.coefficients,
    required this.roots,
    required this.derivative,
    this.discriminant,
    this.plot,
  });

  /// The coefficients of the equation, from the highest degree.
  final List<Complex> coefficients;

  /// The different roots: the real ones first, in ascending order.
  final List<PolynomialRoot> roots;

  /// The coefficients of the derivative of the polynomial, from the highest
  /// degree.
  final List<Complex> derivative;

  /// The discriminant, or null when it is too large and for linear equations,
  /// where it isn't defined.
  final Complex? discriminant;

  /// {@macro polynomial_plot}
  ///
  /// It is null when a coefficient isn't real, or when the values are too
  /// large.
  final PolynomialPlot? plot;

  /// The highest power of `x`.
  int get degree => coefficients.length - 1;

  /// The solved equation, such as `x³ - 2x² - 5x + 6 = 0`.
  String get equationText => '${formatPolynomial(coefficients)} = 0';

  /// The [derivative], such as `3x² - 4x - 5`.
  String get derivativeText => formatPolynomial(derivative);

  /// The polynomial as a product of its factors, such as
  /// `(x + 2)(x - 1)(x - 3)`.
  String get factorsText => formatFactors(
    leading: coefficients.first,
    roots: roots,
    isReal: coefficients.every((value) => value.imaginary == 0),
  );

  /// The [discriminant], or [missingValue] when it is too large.
  ///
  /// It is null for linear equations, where it isn't defined.
  String? get discriminantText {
    return degree < 2 ? null : discriminant?.format() ?? missingValue;
  }

  /// How many roots are real, counting repeated ones.
  int get realCount => _count(roots.where((root) => root.isReal));

  /// How many roots are not real, counting repeated ones.
  int get complexCount => _count(roots.where((root) => !root.isReal));

  /// The roots in one line, such as `-2, 1 (×2)`.
  String get summary => roots.map((root) => root.summary).join(', ');

  int _count(Iterable<PolynomialRoot> roots) {
    return roots.fold(0, (sum, root) => sum + root.multiplicity);
  }

  @override
  List<Object?> get props => [
    coefficients,
    roots,
    derivative,
    discriminant,
    plot,
  ];
}
