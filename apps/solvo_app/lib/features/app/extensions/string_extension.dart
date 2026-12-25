import 'package:equations/equations.dart'
    show ExpressionParser, ExpressionParserX;

/// Extension methods on [String].
extension StringExtension on String {
  /// Rewrites this text in the syntax of the `equations` package, without
  /// checking that it is valid.
  ///
  /// It accepts what people type or paste from a document: `|x|`, `.5`, a
  /// comma as the decimal separator, `π` and the typographic signs for minus,
  /// times and divided by.
  String toExpression() {
    return trim()
        .replaceAll(RegExp('[-–]'), '-')
        .replaceAll(RegExp('[×·]'), '*')
        .replaceAll('÷', '/')
        .replaceAll('π', 'pi')
        .replaceAll(',', '.')
        .replaceAllMapped(RegExp(r'(?<!\d)\.(?=\d)'), (_) => '0.')
        .replaceAllMapped(
          RegExp(r'\|([^|]+)\|'),
          (match) => 'abs(${match.group(1)})',
        );
  }

  /// Reads a number typed by the user, which can also be an expression such as
  /// `pi/2`.
  ///
  /// Returns null when this text isn't a number, or when the number isn't
  /// finite.
  double? toNumber() {
    final expression = toExpression();
    if (!expression.isNumericalExpression) {
      return null;
    }

    final value = const ExpressionParser().evaluate(expression);
    return value.isFinite ? value : null;
  }

  /// Rewrites an expression typed by the user as it is written by hand, such
  /// as `x·sin(x)` for `x * sin(x)` and `π` for `pi`.
  String toMathText() {
    return trim().replaceAll(RegExp(r'\s*\*\s*'), '·').replaceAll('pi', 'π');
  }
}
