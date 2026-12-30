import 'package:equations/equations.dart' show Complex;
import 'package:solvo_solvers_repository/src/common/complex_extension.dart';
import 'package:solvo_solvers_repository/src/common/double_extension.dart';
import 'package:solvo_solvers_repository/src/common/int_extension.dart';

/// A number and what it multiplies, such as `x₂`, or nothing when the name is
/// empty.
typedef SumTerm = (Complex coefficient, String name);

/// The name of the unknown at [index], which starts from 0: `x₁` is the first.
String formatUnknown(int index) => 'x${(index + 1).toSubscript()}';

/// Writes the sum of [terms], such as `2x₁ - x₂ + (1+2i)x₃`.
///
/// Those that are zero are left out. The coefficients are rounded to [digits].
String formatSum(Iterable<SumTerm> terms, {int digits = inputDigits}) {
  final buffer = StringBuffer();

  for (final (coefficient, name) in terms) {
    if (coefficient.isZero) {
      continue;
    }

    final hasTwoParts = coefficient.hasTwoParts;
    final isNegative =
        !hasTwoParts && (coefficient.real < 0 || coefficient.imaginary < 0);
    final size = (isNegative ? -coefficient : coefficient).format(
      digits: digits,
      compact: true,
    );

    if (buffer.isEmpty) {
      buffer.write(isNegative ? '-' : '');
    } else {
      buffer.write(isNegative ? ' - ' : ' + ');
    }

    final isAlone = buffer.isEmpty && name.isEmpty;
    if (hasTwoParts && !isAlone) {
      buffer.write('($size)');
    } else if (size != '1' || name.isEmpty) {
      buffer.write(size);
    }
    buffer.write(name);
  }

  return buffer.isEmpty ? '0' : buffer.toString();
}

/// Writes [values] as a vector, such as `(2, -1.5)`.
String formatVector(
  Iterable<Complex> values, {
  int digits = resultDigits,
}) {
  final texts = values.map(
    (value) => value.format(digits: digits, compact: true),
  );

  return '(${texts.join(', ')})';
}
