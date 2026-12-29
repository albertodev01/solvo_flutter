import 'package:equatable/equatable.dart';
import 'package:solvo_solvers_repository/common/plane_bounds.dart';
import 'package:solvo_solvers_repository/polynomial/polynomial_root.dart';

/// {@template polynomial_plot}
/// What to draw to show a polynomial with real coefficients.
/// {@endtemplate}
class PolynomialPlot extends Equatable {
  /// {@macro polynomial_plot}
  const new({
    required this.coefficients,
    required this.roots,
    required this.bounds,
  });

  /// The coefficients, from the highest degree.
  final List<double> coefficients;

  /// The real roots.
  final List<PolynomialRoot> roots;

  /// The part of the plane with everything of interest: the real roots, the
  /// peaks and the valleys.
  final PlaneBounds bounds;

  /// The value of the polynomial at [x].
  double evaluate(double x) {
    return coefficients.fold(0, (value, next) => value * x + next);
  }

  @override
  List<Object?> get props => [coefficients, roots, bounds];
}
