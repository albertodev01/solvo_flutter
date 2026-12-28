import 'dart:ui' show Rect;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/polynomial/model/polynomial_root.dart';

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
  /// peaks and the valleys. Its `top` is the smallest y value.
  final Rect bounds;

  /// The value of the polynomial at [x].
  double evaluate(double x) {
    return coefficients.fold(0, (value, next) => value * x + next);
  }

  @override
  List<Object?> get props => [coefficients, roots, bounds];
}
