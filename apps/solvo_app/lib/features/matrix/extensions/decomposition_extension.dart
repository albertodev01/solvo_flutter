import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Extension methods on [Decomposition].
extension DecompositionExtension on Decomposition {
  /// The localized name.
  String label(AppLocalizations l10n) => switch (this) {
    Decomposition.lu => 'LU',
    Decomposition.qr => 'QR',
    Decomposition.cholesky => 'Cholesky',
    Decomposition.svd => 'SVD',
    Decomposition.eigen => l10n.matrixEigenDecomposition,
  };

  /// What the factors in [analysis] are, or why there are none.
  String description(AppLocalizations l10n, MatrixAnalysis analysis) {
    final exists = analysis.decompositions.containsKey(this);

    return switch (this) {
      Decomposition.lu => l10n.matrixLuDescription,
      Decomposition.qr => l10n.matrixQrDescription,
      Decomposition.cholesky when exists => l10n.matrixCholeskyDescription(
        analysis.transposeSymbol,
      ),
      Decomposition.cholesky => _choleskyMissing(l10n, analysis),
      Decomposition.svd => l10n.matrixSvdDescription(analysis.transposeSymbol),
      Decomposition.eigen when exists => l10n.matrixEigenDescription,
      Decomposition.eigen => l10n.matrixEigenMissing,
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
