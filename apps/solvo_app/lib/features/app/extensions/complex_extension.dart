import 'package:equations/equations.dart' show Complex;
import 'package:solvo_app/features/app/extensions/double_extension.dart';

/// Extension method on [Complex].
extension ComplexExtension on Complex {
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
