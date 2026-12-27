import 'package:solvo_app/features/matrix/model/matrix_analysis.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';

/// {@template decomposition}
/// The ways to write a matrix as a product, in the order they are shown.
/// {@endtemplate}
enum Decomposition {
  /// Two triangular matrices, after sorting the rows.
  lu,

  /// A matrix with orthonormal columns and a triangular one.
  qr,

  /// A triangular matrix and its transpose. Only for some matrices.
  cholesky,

  /// The singular values between two matrices with orthonormal columns.
  svd,

  /// The eigenvalues between the eigenvectors and their inverse. Only for
  /// some matrices.
  eigen;

  /// The localized name.
  String label(AppLocalizations l10n) => switch (this) {
    lu => 'LU',
    qr => 'QR',
    cholesky => 'Cholesky',
    svd => 'SVD',
    eigen => l10n.matrixEigenDecomposition,
  };

  /// What the factors in [analysis] are, or why there are none.
  String description(AppLocalizations l10n, MatrixAnalysis analysis) {
    final exists = analysis.decompositions.containsKey(this);

    return switch (this) {
      lu => l10n.matrixLuDescription,
      qr => l10n.matrixQrDescription,
      cholesky when exists => l10n.matrixCholeskyDescription(
        analysis.transposeSymbol,
      ),
      cholesky => _choleskyMissing(l10n, analysis),
      svd => l10n.matrixSvdDescription(analysis.transposeSymbol),
      eigen when exists => l10n.matrixEigenDescription,
      eigen => l10n.matrixEigenMissing,
    };
  }

  /// Which of the conditions of the Cholesky decomposition isn't met.
  String _choleskyMissing(AppLocalizations l10n, MatrixAnalysis analysis) {
    final MatrixAnalysis(:isComplex, :isSymmetric) = analysis;

    return switch ((isComplex, isSymmetric)) {
      (false, false) => l10n.matrixCholeskyNotSymmetric,
      (false, true) => l10n.matrixCholeskyNotPositive,
      (true, false) => l10n.matrixCholeskyNotHermitian,
      (true, true) => l10n.matrixCholeskyNotPositiveComplex,
    };
  }
}
