import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/app/extensions/double_extension.dart';
import 'package:solvo_app/features/polynomial/model/polynomial_plot.dart';
import 'package:solvo_app/features/polynomial/model/polynomial_root.dart';

/// {@template polynomial_solution}
/// Everything the page shows about a solved equation.
/// {@endtemplate}
class PolynomialSolution extends Equatable {
  /// {@macro polynomial_solution}
  const new({
    required this.equation,
    required this.roots,
    required this.derivative,
    required this.factors,
    this.discriminant,
    this.plot,
  });

  /// The solved equation.
  final String equation;

  /// The different roots: the real ones first, in ascending order.
  final List<PolynomialRoot> roots;

  /// The derivative of the polynomial.
  final String derivative;

  /// The polynomial as a product of its factors.
  final String factors;

  /// The discriminant, or [missingValue] when it is too large.
  ///
  /// It is null for linear equations, where it isn't defined.
  final String? discriminant;

  /// {@macro polynomial_plot}
  ///
  /// It is null when a coefficient isn't real, or when the values are too
  /// large.
  final PolynomialPlot? plot;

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
    equation,
    roots,
    derivative,
    factors,
    discriminant,
    plot,
  ];
}
