import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Extension methods on [SystemFailure].
extension SystemFailureExtension on SystemFailure {
  /// The localized headline.
  String title(AppLocalizations l10n) => switch (reason) {
    SystemFailureReason.noSolution => l10n.systemNoSolutionTitle,
    SystemFailureReason.manySolutions => l10n.systemManySolutionsTitle,
    SystemFailureReason.notConverged => l10n.systemNotConvergedTitle(
      method.label,
    ),
    _ => l10n.systemUnavailableTitle(method.label),
  };

  /// The localized explanation.
  String message(AppLocalizations l10n) => switch (reason) {
    SystemFailureReason.noSolution => l10n.systemNoSolutionMessage,
    SystemFailureReason.manySolutions => l10n.systemManySolutionsMessage,
    SystemFailureReason.notSymmetric => l10n.matrixCholeskyNotSymmetric,
    SystemFailureReason.notHermitian => l10n.matrixCholeskyNotHermitian,
    SystemFailureReason.notPositive => l10n.matrixCholeskyNotPositive,
    SystemFailureReason.notPositiveComplex =>
      l10n.matrixCholeskyNotPositiveComplex,
    SystemFailureReason.notReal => l10n.systemNotRealMessage,
    SystemFailureReason.zeroOnDiagonal => l10n.systemZeroOnDiagonalMessage,
    SystemFailureReason.notConverged => l10n.systemNotConvergedMessage(
      stepCount,
    ),
  };
}
