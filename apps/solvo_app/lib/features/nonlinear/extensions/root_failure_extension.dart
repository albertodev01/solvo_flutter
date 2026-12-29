import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Extension methods on [RootFailure].
extension RootFailureExtension on RootFailure {
  /// The localized headline.
  String title(AppLocalizations l10n) => switch (this) {
    RootFailure.sameSign => l10n.nonlinearSameSignTitle,
    RootFailure.stopped => l10n.nonlinearStoppedTitle,
    RootFailure.outOfSteps || RootFailure.notZero => l10n.nonlinearNoRootTitle,
  };

  /// The localized explanation, with what to do next.
  String message(AppLocalizations l10n) => switch (this) {
    RootFailure.sameSign => l10n.nonlinearSameSignMessage,
    RootFailure.stopped => l10n.nonlinearStoppedMessage,
    RootFailure.outOfSteps => l10n.nonlinearOutOfStepsMessage,
    RootFailure.notZero => l10n.nonlinearNotZeroMessage,
  };
}
