import 'package:equatable/equatable.dart';
import 'package:solvo_solvers_repository/src/common/expression_evaluator.dart';
import 'package:solvo_solvers_repository/src/common/string_extension.dart';
import 'package:solvo_solvers_repository/src/nonlinear/root_method.dart';

/// {@template nonlinear_equation}
/// An equation to solve and how to do it, with the texts that show it on the
/// page.
/// {@endtemplate}
class NonlinearEquation extends Equatable {
  /// {@macro nonlinear_equation}
  const new({
    required this.evaluator,
    required this.method,
    required this.starts,
    required this.tolerance,
    required this.maxSteps,
    required this.functionLabel,
    required this.startLabels,
  });

  /// Evaluates the function, which is equal to zero in the equation.
  final ExpressionEvaluator evaluator;

  /// {@macro root_method}
  final RootMethod method;

  /// The starting points, as many as [method] needs.
  final List<double> starts;

  /// How precise the root must be.
  final double tolerance;

  /// How many steps [method] can make.
  final int maxSteps;

  /// The function, such as `cos(x) - x`.
  final String functionLabel;

  /// The [starts] as typed by the user, such as `π/2`.
  final List<String> startLabels;

  /// The equation and its starting points in one line, without words that
  /// depend on the language: `cos(x) - x = 0, x₀ = 2` or
  /// `cos(x) - x = 0, [0, 1]`.
  String get label {
    final starts = method.needsInterval
        ? '[${startLabels.join(', ')}]'
        : namedStarts.join(', ');

    return '$functionLabel = 0, $starts';
  }

  /// The starting points with their names, such as `x₀ = 2`.
  List<String> get namedStarts {
    return startLabels.indexed.map((entry) {
      final (index, label) = entry;
      return '${method.startNames[index]} = $label';
    }).toList();
  }

  /// Reads an equation typed by the user, or returns null when any of the
  /// texts is not valid.
  ///
  /// The [startTexts] must be as many as [method] needs.
  static NonlinearEquation? tryParse({
    required String functionText,
    required RootMethod method,
    required List<String> startTexts,
    required String toleranceText,
    required String maxStepsText,
  }) {
    final evaluator = ExpressionEvaluator.tryParse(functionText);
    final starts = startTexts.map((text) => text.toNumber()).nonNulls.toList();
    final tolerance = toleranceText.toTolerance();
    final maxSteps = maxStepsText.toMaxSteps();
    if (evaluator == null ||
        starts.length != startTexts.length ||
        tolerance == null ||
        maxSteps == null) {
      return null;
    }

    return NonlinearEquation(
      evaluator: evaluator,
      method: method,
      starts: starts,
      tolerance: tolerance,
      maxSteps: maxSteps,
      functionLabel: functionText.toMathText(),
      startLabels: startTexts.map((text) => text.toMathText()).toList(),
    );
  }

  @override
  List<Object?> get props => [
    evaluator,
    method,
    starts,
    tolerance,
    maxSteps,
    functionLabel,
    startLabels,
  ];
}
