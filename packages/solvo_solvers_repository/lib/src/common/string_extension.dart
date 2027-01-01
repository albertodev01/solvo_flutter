import 'package:equations/equations.dart'
    show Complex, ExpressionParser, ExpressionParserX;

/// The largest size of a value in a matrix. With larger ones, the determinant
/// may be too big for a [double].
const maxCellValue = 1e50;

/// The largest number of steps that the user can ask a method to make.
const maxStepsLimit = 100;

/// The largest number of characters in a text with a number or an expression.
///
/// The text can come from a link that anyone can edit. The parser calls itself
/// for every parenthesis, so a text with too many of them would crash it, and a
/// very long function would freeze the application.
const maxExpressionLength = 200;

/// Extension methods on [String].
extension StringExtension on String {
  static final _ambiguousComma = RegExp(
    r'(?<![\d.,])[1-9]\d{0,2}(?:,\d{3})+(?!\d)',
  );

  /// Whether this text has a number such as `1,000`, which is a thousand for
  /// some people and one for others.
  ///
  /// Numbers such as `1,5`, `0,125` and `1234,567` can only have a decimal
  /// separator.
  bool get hasAmbiguousComma => contains(_ambiguousComma);

  /// Whether this text has more than [maxExpressionLength] characters, and must
  /// not be given to a parser.
  bool get isTooLong => length > maxExpressionLength;

  /// Rewrites this text in the syntax of the `equations` package, without
  /// checking that it is valid.
  ///
  /// It accepts what people type or paste from a document: `|x|`, `.5`, a
  /// comma as the decimal separator, `π` and the typographic signs for minus,
  /// times and divided by.
  ///
  /// When [hasAmbiguousComma] is true the commas stay, so the text isn't valid:
  /// an error is better than the result of another number.
  String toExpression() {
    final text = hasAmbiguousComma ? this : replaceAll(',', '.');

    return text
        .trim()
        .replaceAll(RegExp('[-–−]'), '-')
        .replaceAll(RegExp('[×·]'), '*')
        .replaceAll('÷', '/')
        .replaceAll('π', 'pi')
        .replaceAllMapped(RegExp(r'(?<!\d)\.(?=\d)'), (_) => '0.')
        .replaceAllMapped(
          RegExp(r'\|([^|]+)\|'),
          (match) => 'abs(${match.group(1)})',
        );
  }

  /// Reads a number typed by the user, which can also be an expression such as
  /// `pi/2`.
  ///
  /// Returns null when this text isn't a number or [isTooLong], or when the
  /// number isn't finite.
  double? toNumber() {
    if (isTooLong) {
      return null;
    }

    final expression = toExpression();
    if (!expression.isNumericalExpression) {
      return null;
    }

    final value = const ExpressionParser().evaluate(expression);
    return value.isFinite ? value : null;
  }

  /// Reads a complex number typed by the user, such as `3+2i` or `1/2`.
  ///
  /// Real numbers can also be expressions such as `sqrt(2)`, as in [toNumber].
  /// Returns null when this text isn't a number or [isTooLong], or when the
  /// number isn't finite.
  Complex? toComplex() {
    if (isTooLong) {
      return null;
    }

    final complex = Complex.tryParse(toExpression());
    if (complex == null) {
      final number = toNumber();
      return number == null ? null : Complex.fromReal(number);
    }

    final isFinite = complex.real.isFinite && complex.imaginary.isFinite;
    return isFinite ? complex : null;
  }

  /// Reads the value of a cell in a matrix, which is zero when it is empty.
  ///
  /// Returns null when this text isn't a complex number, or when the number is
  /// larger than [maxCellValue].
  Complex? toCellValue() {
    if (trim().isEmpty) {
      return const Complex.zero();
    }

    final value = toComplex();
    return value == null || value.abs() > maxCellValue ? null : value;
  }

  /// Reads how precise a result must be, or returns null when this text isn't
  /// a positive number.
  double? toTolerance() {
    final value = toNumber();
    return value != null && value > 0 ? value : null;
  }

  /// Reads how many steps a method can make, or returns null when this text
  /// isn't a whole number between 1 and [maxStepsLimit].
  int? toMaxSteps() {
    final value = int.tryParse(trim());
    return value != null && value >= 1 && value <= maxStepsLimit ? value : null;
  }

  /// Rewrites an expression typed by the user as it is written by hand, such
  /// as `x·sin(x)` for `x * sin(x)` and `π` for `pi`.
  String toMathText() {
    return trim().replaceAll(RegExp(r'\s*\*\s*'), '·').replaceAll('pi', 'π');
  }
}
