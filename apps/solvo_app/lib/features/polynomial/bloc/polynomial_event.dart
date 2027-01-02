/// @docImport 'package:solvo_app/features/polynomial/bloc/polynomial_bloc.dart';
library;

import 'package:equatable/equatable.dart';

/// {@template polynomial_event}
/// Base event class for the [PolynomialBloc] bloc.
/// {@endtemplate}
sealed class PolynomialEvent extends Equatable {
  /// {@macro polynomial_event}
  const new();
}

/// {@template polynomial_degree_changed}
/// Event called when the user chooses a degree, by its name or one at a time.
///
/// A degree different from the current one also clears the equation.
/// {@endtemplate}
class PolynomialDegreeChanged extends PolynomialEvent {
  /// {@macro polynomial_degree_changed}
  const new({
    required this.degree,
    required this.isAnyDegree,
  });

  /// The new degree.
  final int degree;

  /// Whether the user wants to change the degree one at a time.
  final bool isAnyDegree;

  @override
  List<Object?> get props => [degree, isAnyDegree];
}

/// {@template polynomial_coefficient_edited}
/// Event called when the user types a coefficient.
/// {@endtemplate}
class PolynomialCoefficientEdited extends PolynomialEvent {
  /// {@macro polynomial_coefficient_edited}
  const new({
    required this.power,
    required this.text,
  });

  /// The power of `x` that the coefficient multiplies.
  final int power;

  /// What the field contains now.
  final String text;

  @override
  List<Object?> get props => [power, text];
}

/// {@template polynomial_cleared}
/// Event called when the user wants to start again with empty coefficients.
/// {@endtemplate}
class PolynomialCleared extends PolynomialEvent {
  /// {@macro polynomial_cleared}
  const new();

  @override
  List<Object?> get props => [];
}

/// {@template polynomial_submitted}
/// Event called when the user asks for the roots.
/// {@endtemplate}
class PolynomialSubmitted extends PolynomialEvent {
  /// {@macro polynomial_submitted}
  const new();

  @override
  List<Object?> get props => [];
}
