import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/matrix/model/decomposition.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template matrix_analysis}
/// Everything the tool finds out about a square matrix, already formatted.
/// {@endtemplate}
class MatrixAnalysis extends Equatable {
  /// {@macro matrix_analysis}
  const new({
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

  /// Whether at least one value isn't real.
  final bool isComplex;

  /// The determinant.
  final String determinant;

  /// How many rows are linearly independent.
  final String rank;

  /// The sum of the values on the diagonal.
  final String trace;

  /// Whether the matrix is equal to its transpose or, when it [isComplex], to
  /// its conjugate transpose: it is then called Hermitian.
  final bool isSymmetric;

  /// Whether all the values outside the diagonal are zero.
  final bool isDiagonal;

  /// The eigenvalues, as many times as they are repeated.
  final List<String> eigenvalues;

  /// The polynomial whose roots are the [eigenvalues], such as `λ² - 7λ + 11`.
  final String characteristicPolynomial;

  /// The matrix with rows and columns swapped.
  final MatrixFactor transpose;

  /// The inverse matrix, or null when it doesn't exist.
  final MatrixFactor? inverse;

  /// The factors of each decomposition, without those that don't exist.
  final Map<Decomposition, List<MatrixFactor>> decompositions;

  /// Whether the matrix has an [inverse].
  bool get isInvertible => inverse != null;

  /// What marks the transpose of the factors: `ᵀ` or, for the conjugate
  /// transpose, `ᴴ`.
  String get transposeSymbol => isComplex ? 'ᴴ' : 'ᵀ';

  @override
  List<Object?> get props => [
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
