import 'dart:math' as math;

import 'package:solvo_solvers_repository/src/common/int_extension.dart';

/// How many digits results are rounded to, counting from the first one that
/// isn't zero.
const resultDigits = 6;

/// How many digits numbers typed by the user are rounded to. There are more
/// than in results, so that what was typed is still recognizable.
const inputDigits = 10;

/// Shown in place of a number that doesn't exist.
const missingValue = '—';

/// Differences this small, relative to the value, are rounding errors.
const _noise = 1e-9;

/// Extension method on [double].
extension DoubleExtension on double {
  /// Formats this number with at most the given number of significant
  /// [digits], or more when they are needed for the whole part and two
  /// decimals.
  ///
  /// It hides rounding errors, so `3.0000000000000004` becomes `3`. Values
  /// that are very large or very small are written as `1.5×10⁻⁷`. The minus
  /// sign is a hyphen, as people type it, and the decimal separator is a point
  /// in every language, as in scientific software.
  String format({int digits = resultDigits}) {
    if (isNaN) {
      return missingValue;
    }

    final sign = this < 0 ? '-' : '';
    final size = abs();

    if (size.isInfinite) {
      return '$sign∞';
    }

    return '$sign${_formatSize(size, digits)}';
  }
}

String _formatSize(double size, int digits) {
  if (size == 0) {
    return '0';
  }

  if (size >= 1e15 || size < 1e-4) {
    final [factor, exponent] = size
        .toStringAsExponential(digits - 1)
        .split('e');
    return '${_trimZeros(factor)}×10${int.parse(exponent).toSuperscript()}';
  }

  final whole = size.roundToDouble();
  if ((size - whole).abs() <= size * _noise) {
    return whole.toStringAsFixed(0);
  }

  final wholeDigits = (math.log(size) / math.ln10).floor() + 1;
  final decimals = math.max(digits - wholeDigits, 2);
  return _trimZeros(size.toStringAsFixed(decimals));
}

String _trimZeros(String text) {
  return text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;
}
