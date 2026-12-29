import 'dart:math' as math;

import 'package:equations/equations.dart' show Complex, ComplexMatrix, Matrix;
import 'package:solvo_solvers_repository/common/complex_extension.dart';
import 'package:solvo_solvers_repository/common/matrix_factor.dart';

/// Values this small, compared to the largest one of the same matrix, are
/// rounding errors.
const matrixNoise = 1e-13;

/// How many digits the values of real matrices are rounded to.
const _realDigits = 5;

/// How many digits the values of complex matrices are rounded to. There are
/// fewer because each value has two parts.
const _complexDigits = 3;

/// Extension methods on a [Matrix] of complex numbers.
extension ComplexMatrixExtension on Matrix<Complex> {
  /// The size of the largest value.
  double get largestSize {
    return flattenData.map((value) => value.abs()).reduce(math.max);
  }

  /// Whether all the values are real.
  bool get isReal => flattenData.every((value) => value.imaginary == 0);

  /// Whether this matrix is equal to its [conjugateTranspose]. When it is real,
  /// this means that it is symmetric.
  bool get isHermitian => this == conjugateTranspose();

  /// The transpose, with the conjugate of each value.
  ComplexMatrix conjugateTranspose() {
    return ComplexMatrix.fromFlattenedData(
      rows: columnCount,
      columns: rowCount,
      data: transpose().flattenData.map((value) => value.conjugate()).toList(),
    );
  }

  /// Formats the values, without the rounding errors, to show them with the
  /// given [name].
  MatrixFactor toFactor(String name) {
    final noise = largestSize * matrixNoise;
    final rows = toListOfList().map(
      (row) => row.map((value) => value.withoutNoise(noise)).toList(),
    );
    final isReal = rows.every((row) => row.every((v) => v.imaginary == 0));

    return MatrixFactor(
      name: name,
      rows: rows
          .map(
            (row) => row
                .map(
                  (value) => value.format(
                    digits: isReal ? _realDigits : _complexDigits,
                    compact: true,
                  ),
                )
                .toList(),
          )
          .toList(),
    );
  }
}
