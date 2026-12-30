import 'package:equations/equations.dart' show Complex, Matrix;
import 'package:solvo_solvers_repository/src/common/complex_iterable_extension.dart';
import 'package:solvo_solvers_repository/src/common/matrix_factor.dart';

/// Extension methods on a [Matrix] of complex numbers.
extension ComplexMatrixExtension on Matrix<Complex> {
  /// The size of the largest value.
  double get largestSize => flattenData.largestSize;

  /// Whether all the values are real.
  bool get isReal => flattenData.every((value) => value.imaginary == 0);

  /// The values of this matrix with the given [name].
  MatrixFactor toFactor(String name) {
    return MatrixFactor(name: name, values: toListOfList());
  }
}
