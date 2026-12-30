import 'package:equatable/equatable.dart';
import 'package:solvo_solvers_repository/src/common/expression_evaluator.dart';
import 'package:solvo_solvers_repository/src/common/string_extension.dart';

/// {@template definite_integral}
/// An integral to calculate, with the texts that show it on the page.
/// {@endtemplate}
class DefiniteIntegral extends Equatable {
  /// {@macro definite_integral}
  const new({
    required this.evaluator,
    required this.lower,
    required this.upper,
    required this.functionLabel,
    required this.lowerLabel,
    required this.upperLabel,
  });

  /// Evaluates the function to integrate.
  final ExpressionEvaluator evaluator;

  /// Where the interval starts. It can be after [upper], which changes the
  /// sign of the integral.
  final double lower;

  /// Where the interval ends.
  final double upper;

  /// The function, such as `x·sin(x)`.
  final String functionLabel;

  /// The lower bound as typed by the user, such as `0`.
  final String lowerLabel;

  /// The upper bound as typed by the user, such as `π`.
  final String upperLabel;

  /// Reads an integral typed by the user, or returns null when any of the
  /// texts is not valid.
  static DefiniteIntegral? tryParse({
    required String functionText,
    required String lowerText,
    required String upperText,
  }) {
    final evaluator = ExpressionEvaluator.tryParse(functionText);
    final lower = lowerText.toNumber();
    final upper = upperText.toNumber();
    if (evaluator == null || lower == null || upper == null) {
      return null;
    }

    return DefiniteIntegral(
      evaluator: evaluator,
      lower: lower,
      upper: upper,
      functionLabel: functionText.toMathText(),
      lowerLabel: lowerText.toMathText(),
      upperLabel: upperText.toMathText(),
    );
  }

  @override
  List<Object?> get props => [
    evaluator,
    lower,
    upper,
    functionLabel,
    lowerLabel,
    upperLabel,
  ];
}
