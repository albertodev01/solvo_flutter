/// @docImport 'package:solvo_solvers_repository/src/common/string_extension.dart';
library;

import 'package:equations/equations.dart'
    show
        Complex,
        ComplexMatrix,
        MatrixException,
        RealMatrix,
        SystemSolverException;
import 'package:solvo_solvers_repository/src/common/complex_matrix_extension.dart';
import 'package:solvo_solvers_repository/src/common/matrix_factor.dart';
import 'package:solvo_solvers_repository/src/matrix/decomposition.dart';
import 'package:solvo_solvers_repository/src/matrix/matrix_analysis.dart';
import 'package:solvo_solvers_repository/src/matrix/matrix_formatter.dart';

/// {@template matrix_analyzer}
/// Calculates the [MatrixAnalysis] of a square matrix.
/// {@endtemplate}
final class MatrixAnalyzer {
  /// {@macro matrix_analyzer}
  const new();

  /// Analyzes the square matrix with the given [rows], whose values must not
  /// be larger than [maxCellValue].
  MatrixAnalysis analyze(List<List<Complex>> rows) {
    final size = rows.length;
    final matrix = ComplexMatrix.fromData(
      rows: size,
      columns: size,
      data: rows,
    );
    final isComplex = !matrix.isReal;
    final isHermitian = matrix.isHermitian();
    final rank = matrix.rank();
    final isReal = !isComplex || isHermitian;
    final determinant = _determinant(matrix, rank: rank, isReal: isReal);

    return MatrixAnalysis(
      values: rows,
      isComplex: isComplex,
      determinant: determinant,
      rank: rank,
      trace: matrix.trace(),
      isSymmetric: isHermitian,
      isDiagonal: matrix.isDiagonal(),
      eigenvalues: _eigenvalues(matrix),
      characteristicPolynomial: _characteristicPolynomial(
        matrix,
        determinant: determinant,
        isReal: isReal,
      ),
      transpose: matrix.transpose().toFactor('Aᵀ'),
      inverse: _inverse(matrix),
      decompositions: _decompositions(
        matrix,
        isComplex: isComplex,
        isHermitian: isHermitian,
      ),
    );
  }

  /// The determinant, which is exactly zero when the rows aren't independent,
  /// and real when [isReal].
  Complex _determinant(
    ComplexMatrix matrix, {
    required int rank,
    required bool isReal,
  }) {
    if (rank < matrix.rowCount) {
      return const Complex.zero();
    }

    final value = matrix.determinant();
    return isReal ? Complex.fromReal(value.real) : value;
  }

  /// The eigenvalues in the order in which they are shown: their rounding
  /// errors must not change it.
  List<Complex> _eigenvalues(ComplexMatrix matrix) {
    final largest = matrix.largestSize;
    final entries =
        matrix
            .eigenvalues()
            .map(
              (value) => (
                value: value,
                cleaned: cleanEigenvalue(value, largest: largest),
              ),
            )
            .toList()
          ..sort((a, b) {
            final order = a.cleaned.real.compareTo(b.cleaned.real);
            return order == 0
                ? a.cleaned.imaginary.compareTo(b.cleaned.imaginary)
                : order;
          });

    return entries.map((entry) => entry.value).toList();
  }

  /// The coefficients of the characteristic polynomial, from the highest power.
  ///
  /// The last one comes from the [determinant], so that they always agree. All
  /// of them are real when [isReal].
  List<Complex> _characteristicPolynomial(
    ComplexMatrix matrix, {
    required Complex determinant,
    required bool isReal,
  }) {
    final degree = matrix.rowCount;
    final coefficients = matrix.characteristicPolynomial().coefficients;
    final last = degree.isEven ? determinant : -determinant;

    return [
      const Complex.fromReal(1),
      ...coefficients
          .take(degree)
          .skip(1)
          .map((value) => isReal ? Complex.fromReal(value.real) : value),
      last,
    ];
  }

  MatrixFactor? _inverse(ComplexMatrix matrix) {
    try {
      return matrix.inverse().toFactor('A⁻¹');
    } on MatrixException {
      return null;
    }
  }

  Map<Decomposition, List<MatrixFactor>> _decompositions(
    ComplexMatrix matrix, {
    required bool isComplex,
    required bool isHermitian,
  }) {
    final symbol = isComplex ? 'ᴴ' : 'ᵀ';
    final [lower, upper, permutation] = matrix.luDecomposition();
    final [q, r] = matrix.qrDecomposition();
    final [sigma, u, v] = matrix.singleValueDecomposition();

    return {
      Decomposition.lu: [
        permutation.toFactor('P'),
        lower.toFactor('L'),
        upper.toFactor('U'),
      ],
      Decomposition.qr: [
        q.toFactor('Q'),
        r.toFactor('R'),
      ],
      Decomposition.cholesky: ?_cholesky(
        matrix,
        symbol: symbol,
        isHermitian: isHermitian,
      ),
      Decomposition.svd: [
        u.toFactor('U'),
        sigma.toFactor('Σ'),
        v.conjugateTranspose().toFactor('V$symbol'),
      ],
      Decomposition.eigen: ?_eigen(matrix, isComplex: isComplex),
    };
  }

  /// The package doesn't notice when the matrix isn't Hermitian: the factors
  /// would then be wrong.
  List<MatrixFactor>? _cholesky(
    ComplexMatrix matrix, {
    required String symbol,
    required bool isHermitian,
  }) {
    if (!isHermitian) {
      return null;
    }

    try {
      final [lower, upper] = matrix.choleskyDecomposition();
      return [lower.toFactor('L'), upper.toFactor('L$symbol')];
    } on SystemSolverException {
      return null;
    }
  }

  List<MatrixFactor>? _eigen(ComplexMatrix matrix, {required bool isComplex}) {
    try {
      final realFactors = isComplex ? null : _realEigen(matrix);
      final [v, d, inverse] = realFactors ?? matrix.eigenDecomposition();
      return [v.toFactor('V'), d.toFactor('D'), inverse.toFactor('V⁻¹')];
    } on MatrixException {
      return null;
    }
  }

  /// The factors of a [matrix] with only real values, or null when some of its
  /// eigenvalues aren't real.
  ///
  /// The algorithm for complex matrices may find complex eigenvectors even
  /// when there are real ones.
  List<ComplexMatrix>? _realEigen(ComplexMatrix matrix) {
    final size = matrix.rowCount;
    final factors = RealMatrix.fromFlattenedData(
      rows: size,
      columns: size,
      data: matrix.flattenData.map((value) => value.real).toList(),
    ).eigenDecomposition();
    if (!factors[1].isDiagonal()) {
      return null;
    }

    return factors
        .map(
          (factor) => ComplexMatrix.fromFlattenedData(
            rows: size,
            columns: size,
            data: factor.flattenData.map(Complex.fromReal).toList(),
          ),
        )
        .toList();
  }
}
