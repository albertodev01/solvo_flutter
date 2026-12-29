import 'package:equations/equations.dart' show Complex, ComplexMatrix, Matrix;
import 'package:solvo_solvers_repository/common/complex_iterable_extension.dart';
import 'package:solvo_solvers_repository/common/matrix_factor.dart';

/// Extension methods on a [Matrix] of complex numbers.
extension ComplexMatrixExtension on Matrix<Complex> {
  /// The size of the largest value.
  double get largestSize => flattenData.largestSize;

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

  /// The values of this matrix with the given [name].
  MatrixFactor toFactor(String name) {
    return MatrixFactor(name: name, values: toListOfList());
  }
}
