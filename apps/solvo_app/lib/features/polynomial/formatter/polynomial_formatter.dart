import 'package:equations/equations.dart' show Complex;
import 'package:solvo_app/features/app/extensions/complex_extension.dart';
import 'package:solvo_app/features/app/extensions/double_extension.dart';
import 'package:solvo_app/features/app/extensions/int_extension.dart';
import 'package:solvo_app/features/polynomial/model/polynomial_root.dart';

/// The highest degree whose coefficients are named with letters: `a` to `e`.
const _maxLetteredDegree = 4;

/// The name of the coefficient of `x` to the [power], in a polynomial of the
/// given [degree].
String _coefficientName(int power, int degree) {
  return degree <= _maxLetteredDegree
      ? 'abcde'[degree - power]
      : 'a${power.toSubscript()}';
}

/// Writes `x` to the [power], or nothing when [power] is zero.
String formatPower(int power) => switch (power) {
  0 => '',
  1 => 'x',
  _ => 'x${power.toSuperscript()}',
};

/// Writes the polynomial with the given [coefficients], from the highest
/// degree, such as `x³ - 2x² - 5x + 6`.
///
/// Coefficients that are null are not known yet and are shown as `?`. The
/// others are rounded to [digits].
String formatPolynomial(
  List<Complex?> coefficients, {
  int digits = inputDigits,
}) {
  final buffer = StringBuffer();

  for (final (index, coefficient) in coefficients.indexed) {
    if (coefficient != null && coefficient.isZero) {
      continue;
    }

    final power = coefficients.length - 1 - index;
    final text = _formatCoefficient(
      coefficient,
      omitOne: power > 0,
      digits: digits,
    );
    final isNegative = text.startsWith('-');

    if (buffer.isEmpty) {
      buffer.write(text);
    } else {
      buffer
        ..write(isNegative ? ' - ' : ' + ')
        ..write(isNegative ? text.substring(1) : text);
    }
    buffer.write(formatPower(power));
  }

  return buffer.isEmpty ? '0' : buffer.toString();
}

/// Writes a polynomial of the given [degree] with names in place of the
/// coefficients, such as `ax² + bx + c`.
///
/// Degrees above four leave out the terms in the middle.
String formatGeneralPolynomial(int degree) {
  String termOf(int power) {
    return '${_coefficientName(power, degree)}${formatPower(power)}';
  }

  if (degree <= _maxLetteredDegree) {
    return List.generate(
      degree + 1,
      (index) => termOf(degree - index),
    ).join(' + ');
  }

  return '${termOf(degree)} + ${termOf(degree - 1)} + … + ${termOf(0)}';
}

/// Writes a polynomial as the product of its factors, such as
/// `2(x + 2)(x - 1)²`.
///
/// When [isReal], each pair of conjugate [roots] gives one factor with real
/// coefficients, such as `(x² + 1)`.
///
/// The spaces are non-breaking and each minus sign is followed by a word
/// joiner, so that long results go to a new line between two factors rather
/// than inside one.
String formatFactors({
  required Complex leading,
  required List<PolynomialRoot> roots,
  required bool isReal,
}) {
  final buffer = StringBuffer(
    _formatCoefficient(leading, omitOne: true, digits: inputDigits),
  );

  for (final PolynomialRoot(:value, :multiplicity) in roots) {
    if (isReal && value.imaginary < 0) {
      continue;
    }

    buffer.write(
      isReal && value.imaginary > 0 ? _pairFactor(value) : _factor(value),
    );
    if (multiplicity > 1) {
      buffer.write(multiplicity.toSuperscript());
    }
  }

  return buffer.toString().replaceAll(' ', '\u00A0').replaceAll('-', '-\u2060');
}

String _factor(Complex root) {
  if (root.isZero) {
    return 'x';
  }

  final hasTwoParts = root.real != 0 && root.imaginary != 0;
  return hasTwoParts
      ? '(x - (${root.format()}))'
      : '(${_formatFactor([const Complex.fromReal(1), -root])})';
}

String _pairFactor(Complex root) {
  final factor = _formatFactor([
    const Complex.fromReal(1),
    Complex.fromReal(-2 * root.real),
    Complex.fromReal(
      root.real * root.real + root.imaginary * root.imaginary,
    ),
  ]);

  return '($factor)';
}

String _formatFactor(List<Complex> coefficients) {
  return formatPolynomial(coefficients, digits: resultDigits);
}

String _formatCoefficient(
  Complex? coefficient, {
  required bool omitOne,
  required int digits,
}) {
  if (coefficient == null) {
    return '?';
  }

  final text = coefficient.format(digits: digits);
  if (coefficient.real != 0 && coefficient.imaginary != 0) {
    return '($text)';
  }

  return switch (text) {
    '1' when omitOne => '',
    '-1' when omitOne => '-',
    _ => text,
  };
}
