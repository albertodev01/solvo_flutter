import 'package:equations/equations.dart' show Complex;
import 'package:solvo_solvers_repository/src/common/double_extension.dart';

/// Extension methods on [Complex].
extension ComplexExtension on Complex {
  /// Whether neither the real nor the imaginary part is zero.
  bool get hasTwoParts => real != 0 && imaginary != 0;

  /// Removes the parts of this number that are not larger than [noise], because
  /// they are only rounding errors.
  Complex withoutNoise(double noise) {
    return Complex(
      real.abs() <= noise ? 0 : real,
      imaginary.abs() <= noise ? 0 : imaginary,
    );
  }

  /// Formats this number as `a + bi`, leaving out the parts that are zero.
  ///
  /// Each part is rounded to [digits] like in [DoubleExtension.format]. Where
  /// space is tight, [compact] removes the spaces around the sign: `a+bi`.
  String format({int digits = resultDigits, bool compact = false}) {
    if (imaginary == 0) {
      return real.format(digits: digits);
    }

    final size = imaginary.abs().format(digits: digits);
    final imaginaryPart = size == '1' ? 'i' : '${size}i';
    final isNegative = imaginary < 0;

    if (real == 0) {
      return '${isNegative ? '-' : ''}$imaginaryPart';
    }

    final realPart = real.format(digits: digits);
    final sign = isNegative ? '-' : '+';
    return compact
        ? '$realPart$sign$imaginaryPart'
        : '$realPart $sign $imaginaryPart';
  }
}
