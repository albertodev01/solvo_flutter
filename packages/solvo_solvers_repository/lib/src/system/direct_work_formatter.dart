import 'package:equations/equations.dart' show Complex, ComplexMatrix;
import 'package:solvo_solvers_repository/src/common/complex_extension.dart';
import 'package:solvo_solvers_repository/src/common/complex_matrix_extension.dart';
import 'package:solvo_solvers_repository/src/common/matrix_factor.dart';
import 'package:solvo_solvers_repository/src/system/linear_system.dart';
import 'package:solvo_solvers_repository/src/system/system_formatter.dart';
import 'package:solvo_solvers_repository/src/system/system_work.dart';

/// How many digits the values in the lines of a [DirectWork] are rounded to,
/// when the system is real and when it isn't.
const ({int real, int complex}) _lineDigits = (real: 4, complex: 3);

/// Explains how the Gauss method solved [system].
///
/// The elimination gives the [upper] matrix and the [reduced] known values,
/// which lead to the [values] of the unknowns.
DirectWork describeGauss(
  LinearSystem system, {
  required ComplexMatrix upper,
  required List<Complex> reduced,
  required List<Complex> values,
}) {
  return DirectWork(
    factors: [_augment(upper, reduced)],
    lines: _backSubstitution(system, upper, reduced, values),
  );
}

/// Explains how the LU method solved [system].
///
/// The [order] has the index of the equation that each row of the factors comes
/// from. The [lower] matrix gives the [reduced] known values, and the [upper]
/// one the [values] of the unknowns.
DirectWork describeLu(
  LinearSystem system, {
  required ComplexMatrix lower,
  required ComplexMatrix upper,
  required List<int> order,
  required List<Complex> reduced,
  required List<Complex> values,
}) {
  final hasOrder = order.indexed.any((entry) => entry.$1 != entry.$2);
  final digits = _digitsOf(system);
  final right = hasOrder ? 'P · b' : 'b';

  return DirectWork(
    factors: [lower.toFactor('L'), upper.toFactor('U')],
    formula: hasOrder ? 'P · A = L · U' : 'A = L · U',
    rowOrder: hasOrder ? order.map((row) => row + 1).join(', ') : null,
    lines: [
      'L · y = $right  →  y = ${formatVector(reduced, digits: digits)}',
      'U · x = y  →  x = ${formatVector(values, digits: digits)}',
    ],
  );
}

/// Explains how the Cholesky method solved [system].
///
/// The [lower] matrix gives the [reduced] known values, and the [upper] one the
/// [values] of the unknowns.
DirectWork describeCholesky(
  LinearSystem system, {
  required ComplexMatrix lower,
  required ComplexMatrix upper,
  required List<Complex> reduced,
  required List<Complex> values,
}) {
  final upperName = system.matrix.isReal ? 'Lᵀ' : 'Lᴴ';
  final digits = _digitsOf(system);

  return DirectWork(
    factors: [lower.toFactor('L'), upper.toFactor(upperName)],
    formula: 'A = L · $upperName',
    lines: [
      'L · y = b  →  y = ${formatVector(reduced, digits: digits)}',
      '$upperName · x = y  →  x = ${formatVector(values, digits: digits)}',
    ],
  );
}

/// The matrix after the elimination, with the known values beside it.
MatrixFactor _augment(ComplexMatrix upper, List<Complex> known) {
  return MatrixFactor(
    name: 'U | c',
    values: upper.toListOfList().indexed.map((entry) {
      final (row, values) = entry;
      return [...values, known[row]];
    }).toList(),
    isAugmented: true,
  );
}

/// How each unknown comes from the ones after it, starting from the last,
/// such as `x₁ = (5 - x₂) / 2 = 2`.
List<String> _backSubstitution(
  LinearSystem system,
  ComplexMatrix upper,
  List<Complex> known,
  List<Complex> values,
) {
  final digits = _digitsOf(system);
  final noise = upper.largestSize * matrixNoise;

  return List.generate(system.size, (index) {
    final row = system.size - 1 - index;
    final name = formatUnknown(row);
    final value = values[row].format(compact: true);

    final terms = <SumTerm>[
      (known[row], ''),
      ...Iterable<int>.generate(system.size).skip(row + 1).map((column) {
        final coefficient = upper(row, column).withoutNoise(noise);
        return (-coefficient, formatUnknown(column));
      }),
    ].where((term) => !term.$1.isZero);
    final sum = formatSum(terms, digits: digits);
    final divisor = upper(row, row);
    final divisorText = divisor.format(digits: digits, compact: true);

    if (divisorText == '1') {
      final isKnown = terms.every((term) => term.$2.isEmpty);
      return isKnown ? '$name = $value' : '$name = $sum = $value';
    }

    final isShort = terms.length <= 1 && !known[row].hasTwoParts;
    final top = isShort ? sum : '($sum)';
    final bottom = divisor.imaginary == 0 ? divisorText : '($divisorText)';
    return '$name = $top / $bottom = $value';
  });
}

int _digitsOf(LinearSystem system) {
  return system.isReal ? _lineDigits.real : _lineDigits.complex;
}
