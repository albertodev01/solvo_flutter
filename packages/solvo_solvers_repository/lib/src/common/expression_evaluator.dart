import 'package:equatable/equatable.dart';
import 'package:equations/equations.dart'
    show ExpressionParser, ExpressionParserX;
import 'package:solvo_solvers_repository/src/common/string_extension.dart';

/// {@template expression_evaluator}
/// Evaluates an expression that is already known to be valid.
/// {@endtemplate}
class ExpressionEvaluator extends Equatable {
  /// {@macro expression_evaluator}
  const new(this.expression);

  /// The expression, in the syntax of [ExpressionParser].
  final String expression;

  static const _parser = ExpressionParser();

  /// The value of the expression at [x], which is not finite where the
  /// function is undefined.
  double evaluate(double x) => _parser.evaluateOn(expression, x);

  /// Reads a function of `x` typed by the user, or returns null when [text]
  /// isn't one or is longer than [maxExpressionLength].
  ///
  /// See [StringExtension.toExpression] for what it accepts besides the syntax
  /// of [ExpressionParser].
  static ExpressionEvaluator? tryParse(String text) {
    if (text.isTooLong) {
      return null;
    }

    final expression = text.toExpression();
    return expression.isRealFunction ? ExpressionEvaluator(expression) : null;
  }

  @override
  List<Object?> get props => [expression];
}
