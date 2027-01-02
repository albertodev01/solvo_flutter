/// @docImport 'package:solvo_app/features/polynomial/bloc/polynomial_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template polynomial_state}
/// The state of the [PolynomialBloc] bloc.
/// {@endtemplate}
class PolynomialState extends Equatable {
  /// {@macro polynomial_state}
  const new({
    this.degree = 2,
    this.isAnyDegree = false,
    this.texts = const {},
    this.invalidPowers = const {},
    this.hasFailed = false,
    this.solution,
  });

  /// Reads what [toParameters] wrote, or returns null when [parameters] has no
  /// coefficients or their number isn't valid.
  static PolynomialState? tryFromParameters(Map<String, String> parameters) {
    final texts = parameters[_coefficientsKey]?.split(_separator);
    final degree = (texts?.length ?? 0) - 1;
    if (texts == null || degree < minDegree || degree > maxDegree) {
      return null;
    }

    final coefficients = texts.indexed.map((entry) {
      final (index, text) = entry;
      return MapEntry(degree - index, text);
    });

    return PolynomialState(
      degree: degree,
      isAnyDegree: degree > maxNamedDegree,
      texts: Map.fromEntries(
        coefficients.where((entry) => entry.value.isNotEmpty),
      ),
    );
  }

  // These are in saved calculations and in links: changing them breaks both.
  static const _coefficientsKey = 'c';

  /// No valid coefficient has it, while a comma can be the decimal separator.
  static const _separator = ';';

  /// The lowest degree of an equation.
  static const minDegree = 1;

  /// The highest degree of an equation.
  static const maxDegree = 8;

  /// The highest degree that can be chosen by its name.
  static const maxNamedDegree = 4;

  /// The degree of the equation.
  final int degree;

  /// Whether the user changes the degree one at a time, instead of choosing
  /// it by its name.
  final bool isAnyDegree;

  /// What the user typed for the coefficient of each power of `x`. Those never
  /// edited are missing.
  final Map<int, String> texts;

  /// The powers whose coefficients couldn't be used when the user asked for
  /// the roots.
  final Set<int> invalidPowers;

  /// Whether the coefficients are valid, but the roots can't be calculated.
  final bool hasFailed;

  /// Everything the page shows about the solved equation.
  ///
  /// It is null until the user asks for it, and after every change of the
  /// equation.
  final PolynomialSolution? solution;

  /// The powers of `x` in the equation, from the highest.
  List<int> get powers => List.generate(
    degree + 1,
    (index) => degree - index,
  );

  /// The value of each coefficient, from the highest degree, or null for those
  /// that aren't numbers. Empty ones are zero.
  List<Complex?> get coefficients {
    return powers.map((power) {
      final text = textOf(power).trim();
      return text.isEmpty ? const Complex.zero() : text.toComplex();
    }).toList();
  }

  /// The equation as typed so far, or its general form while it is empty.
  String get equation {
    final isEmpty = powers.every((power) => textOf(power).trim().isEmpty);
    final polynomial = isEmpty
        ? formatGeneralPolynomial(degree)
        : formatPolynomial(coefficients);

    return '$polynomial = 0';
  }

  /// What the user typed for the coefficient of `x` to the [power].
  String textOf(int power) => texts[power] ?? '';

  /// This state without the results: all that the form shows.
  ///
  /// It is equal to the one of another state when the form doesn't change, so
  /// the page can select it to not build the form again.
  PolynomialState get input => copyWith(
    hasFailed: false,
    solution: () => null,
  );

  /// The coefficients typed by the user, from the highest degree, in a form
  /// that can go in a link.
  Map<String, String> toParameters() {
    return {_coefficientsKey: powers.map(textOf).join(_separator)};
  }

  /// Creates a copy of this object with the given fields replaced.
  ///
  /// [solution] is a function so that it can be replaced with null.
  PolynomialState copyWith({
    int? degree,
    bool? isAnyDegree,
    Map<int, String>? texts,
    Set<int>? invalidPowers,
    bool? hasFailed,
    PolynomialSolution? Function()? solution,
  }) {
    return PolynomialState(
      degree: degree ?? this.degree,
      isAnyDegree: isAnyDegree ?? this.isAnyDegree,
      texts: texts ?? this.texts,
      invalidPowers: invalidPowers ?? this.invalidPowers,
      hasFailed: hasFailed ?? this.hasFailed,
      solution: solution == null ? this.solution : solution(),
    );
  }

  @override
  List<Object?> get props => [
    degree,
    isAnyDegree,
    texts,
    invalidPowers,
    hasFailed,
    solution,
  ];
}
