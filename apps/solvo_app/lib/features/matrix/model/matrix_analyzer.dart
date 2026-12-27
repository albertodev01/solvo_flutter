import 'dart:math' as math;

import 'package:equations/equations.dart'
    show
        Complex,
        ComplexMatrix,
        Matrix,
        MatrixException,
        RealMatrix,
        SystemSolverException;
import 'package:solvo_app/features/app/extensions/complex_extension.dart';
import 'package:solvo_app/features/app/extensions/int_extension.dart';
import 'package:solvo_app/features/matrix/model/decomposition.dart';
import 'package:solvo_app/features/matrix/model/matrix_analysis.dart';
import 'package:solvo_app/features/matrix/model/matrix_factor.dart';

/// {@template matrix_analyzer}
/// Calculates the [MatrixAnalysis] of a square matrix.
/// {@endtemplate}
final class MatrixAnalyzer {
  /// {@macro matrix_analyzer}
  const new();

  /// The largest value a matrix can have. With larger ones, the determinant
  /// may be too big for a [double].
  static const maxValue = 1e50;

  /// Values this small, compared to the largest one of the same matrix, are
  /// rounding errors.
  static const _noise = 1e-13;

  /// The same as [_noise], for the coefficients of the characteristic
  /// polynomial. It is smaller because their sizes can be very different.
  static const _coefficientNoise = 1e-15;

  /// One part of an eigenvalue is a rounding error when it is this small
  /// compared to the other. Repeated eigenvalues are much less accurate than
  /// the rest.
  static const _eigenvalueNoise = 1e-7;

  /// How many digits the values of real matrices are rounded to.
  static const _realDigits = 5;

  /// How many digits the values of complex matrices are rounded to. There are
  /// fewer because each value has two parts.
  static const _complexDigits = 3;

  /// Analyzes the square matrix with the given [rows], whose values must not
  /// be larger than [maxValue].
  MatrixAnalysis analyze(List<List<Complex>> rows) {
    final size = rows.length;
    final matrix = ComplexMatrix.fromData(
      rows: size,
      columns: size,
      data: rows,
    );
    final isComplex = matrix.flattenData.any((value) => value.imaginary != 0);
    final isHermitian = matrix == _conjugateTranspose(matrix);
    final rank = matrix.rank();
    final determinant = rank < size
        ? const Complex.zero()
        : _clean(
            matrix.determinant(),
            isReal: !isComplex || isHermitian,
          );

    return MatrixAnalysis(
      isComplex: isComplex,
      determinant: determinant.format(),
      rank: '$rank',
      trace: matrix.trace().format(),
      isSymmetric: isHermitian,
      isDiagonal: matrix.isDiagonal(),
      eigenvalues: _eigenvalues(matrix),
      characteristicPolynomial: _characteristicPolynomial(
        matrix,
        determinant: determinant,
        isReal: !isComplex || isHermitian,
      ),
      transpose: _factor('Aᵀ', matrix.transpose()),
      inverse: _inverse(matrix),
      decompositions: _decompositions(
        matrix,
        isComplex: isComplex,
        isHermitian: isHermitian,
      ),
    );
  }

  List<String> _eigenvalues(ComplexMatrix matrix) {
    final noise = _largest(matrix) * _noise;
    final values =
        matrix.eigenvalues().map((value) {
          final size = value.abs() * _eigenvalueNoise;
          return _clean(value, noise: math.max(noise, size));
        }).toList()..sort((first, second) {
          final order = first.real.compareTo(second.real);
          return order == 0
              ? first.imaginary.compareTo(second.imaginary)
              : order;
        });

    return values.map((value) => value.format()).toList();
  }

  /// Writes the characteristic polynomial, from the highest power.
  ///
  /// The last coefficient comes from the [determinant], so that they always
  /// agree. All of them are real when [isReal].
  String _characteristicPolynomial(
    ComplexMatrix matrix, {
    required Complex determinant,
    required bool isReal,
  }) {
    final degree = matrix.rowCount;
    final largest = _largest(matrix);
    final coefficients = matrix.characteristicPolynomial().coefficients;
    final buffer = StringBuffer(_power(degree));

    for (var i = 1; i < degree; i++) {
      final coefficient = _clean(
        coefficients[i],
        noise: math.pow(largest, i) * _coefficientNoise,
        isReal: isReal,
      );
      buffer.write(_term(coefficient, _power(degree - i)));
    }

    buffer.write(_term(degree.isEven ? determinant : -determinant, ''));
    return buffer.toString();
  }

  String _power(int exponent) {
    return exponent == 1 ? 'λ' : 'λ${exponent.toSuperscript()}';
  }

  /// Writes a term that isn't the first one, with its sign.
  String _term(Complex coefficient, String power) {
    final Complex(:real, :imaginary) = coefficient;
    if (real == 0 && imaginary == 0) {
      return '';
    }
    if (real != 0 && imaginary != 0) {
      return ' + (${coefficient.format()})$power';
    }

    final isNegative = real < 0 || imaginary < 0;
    final size = (isNegative ? -coefficient : coefficient).format();
    final factor = size == '1' && power.isNotEmpty ? '' : size;
    return ' ${isNegative ? '-' : '+'} $factor$power';
  }

  MatrixFactor? _inverse(ComplexMatrix matrix) {
    try {
      return _factor('A⁻¹', matrix.inverse());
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
        _factor('P', permutation),
        _factor('L', lower),
        _factor('U', upper),
      ],
      Decomposition.qr: [
        _factor('Q', q),
        _factor('R', r),
      ],
      Decomposition.cholesky: ?_cholesky(
        matrix,
        symbol: symbol,
        isHermitian: isHermitian,
      ),
      Decomposition.svd: [
        _factor('U', u),
        _factor('Σ', sigma),
        _factor('V$symbol', _conjugateTranspose(v)),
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
      return [_factor('L', lower), _factor('L$symbol', upper)];
    } on SystemSolverException {
      return null;
    }
  }

  List<MatrixFactor>? _eigen(ComplexMatrix matrix, {required bool isComplex}) {
    try {
      final realFactors = isComplex ? null : _realEigen(matrix);
      final [v, d, inverse] = realFactors ?? matrix.eigenDecomposition();
      return [_factor('V', v), _factor('D', d), _factor('V⁻¹', inverse)];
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

  ComplexMatrix _conjugateTranspose(Matrix<Complex> matrix) {
    return ComplexMatrix.fromFlattenedData(
      rows: matrix.columnCount,
      columns: matrix.rowCount,
      data: matrix
          .transpose()
          .flattenData
          .map((value) => value.conjugate())
          .toList(),
    );
  }

  MatrixFactor _factor(String name, Matrix<Complex> matrix) {
    final noise = _largest(matrix) * _noise;
    final rows = matrix.toListOfList().map(
      (row) => row.map((value) => _clean(value, noise: noise)).toList(),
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

  /// The size of the largest value of [matrix].
  double _largest(Matrix<Complex> matrix) {
    return matrix.flattenData.map((value) => value.abs()).reduce(math.max);
  }

  /// Removes the parts of [value] that are only rounding errors.
  Complex _clean(Complex value, {double noise = 0, bool isReal = false}) {
    final Complex(:real, :imaginary) = value;

    return Complex(
      real.abs() <= noise ? 0 : real,
      isReal || imaginary.abs() <= noise ? 0 : imaginary,
    );
  }
}
