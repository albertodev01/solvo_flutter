import 'package:equatable/equatable.dart';
import 'package:equations/equations.dart' show Complex;
import 'package:solvo_solvers_repository/src/common/complex_extension.dart';
import 'package:solvo_solvers_repository/src/common/complex_iterable_extension.dart';
import 'package:solvo_solvers_repository/src/common/matrix_factor.dart';
import 'package:solvo_solvers_repository/src/matrix/decomposition.dart';
import 'package:solvo_solvers_repository/src/matrix/matrix_formatter.dart';

/// {@template matrix_analysis}
/// Everything that can be calculated from a square matrix.
///
/// The values aren't rounded, while the texts that show them are.
/// {@endtemplate}
class MatrixAnalysis extends Equatable {
  /// {@macro matrix_analysis}
  const new({
    required this.values,
    required this.isComplex,
    required this.determinant,
    required this.rank,
    required this.trace,
    required this.isSymmetric,
    required this.isDiagonal,
    required this.eigenvalues,
    required this.characteristicPolynomial,
    required this.transpose,
    required this.inverse,
    required this.decompositions,
  });

  /// The values of each row of the matrix.
  final List<List<Complex>> values;

  /// Whether at least one value isn't real.
  final bool isComplex;

  /// The determinant.
  final Complex determinant;

  /// How many rows are linearly independent.
  final int rank;

  /// The sum of the values on the diagonal.
  final Complex trace;

  /// Whether the matrix is equal to its transpose or, when it [isComplex], to
  /// its conjugate transpose: it is then called Hermitian.
  final bool isSymmetric;

  /// Whether all the values outside the diagonal are zero.
  final bool isDiagonal;

  /// The eigenvalues, as many times as they are repeated and sorted by real
  /// part. Some of their parts can be rounding errors in place of zeros.
  final List<Complex> eigenvalues;

  /// The coefficients of the polynomial whose roots are the [eigenvalues], from
  /// the highest power.
  final List<Complex> characteristicPolynomial;

  /// The matrix with rows and columns swapped.
  final MatrixFactor transpose;

  /// The inverse matrix, or null when it doesn't exist.
  final MatrixFactor? inverse;

  /// The factors of each decomposition, without those that don't exist.
  final Map<Decomposition, List<MatrixFactor>> decompositions;

  /// The [determinant], such as `11`.
  String get determinantText => determinant.format();

  /// The [trace], such as `7`.
  String get traceText => trace.format();

  /// The [eigenvalues] without the rounding errors, such as `2.38197`.
  List<String> get eigenvalueTexts {
    final largest = _largest;

    return eigenvalues
        .map((value) => cleanEigenvalue(value, largest: largest).format())
        .toList();
  }

  /// The [characteristicPolynomial] without the rounding errors, such as
  /// `λ² - 7λ + 11`.
  String get characteristicPolynomialText {
    return formatCharacteristicPolynomial(
      characteristicPolynomial,
      largest: _largest,
    );
  }

  /// Whether the matrix has an [inverse].
  bool get isInvertible => inverse != null;

  /// What marks the transpose of the factors: `ᵀ` or, for the conjugate
  /// transpose, `ᴴ`.
  String get transposeSymbol => isComplex ? 'ᴴ' : 'ᵀ';

  double get _largest => values.expand((row) => row).largestSize;

  @override
  List<Object?> get props => [
    values,
    isComplex,
    determinant,
    rank,
    trace,
    isSymmetric,
    isDiagonal,
    eigenvalues,
    characteristicPolynomial,
    transpose,
    inverse,
    decompositions,
  ];
}
