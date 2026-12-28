import 'package:solvo_app/l10n/generated/app_localizations.dart';

/// {@template root_failure}
/// Why a method didn't find a root.
/// {@endtemplate}
enum RootFailure {
  /// The function has the same sign at both ends of the interval.
  sameSign,

  /// The method reached a point from which it can't continue.
  stopped,

  /// The method used all of its steps.
  outOfSteps,

  /// The guesses converge to a point where the function isn't zero, such as an
  /// asymptote.
  notZero;

  /// The localized headline.
  String title(AppLocalizations l10n) => switch (this) {
    sameSign => l10n.nonlinearSameSignTitle,
    stopped => l10n.nonlinearStoppedTitle,
    outOfSteps || notZero => l10n.nonlinearNoRootTitle,
  };

  /// The localized explanation, with what to do next.
  String message(AppLocalizations l10n) => switch (this) {
    sameSign => l10n.nonlinearSameSignMessage,
    stopped => l10n.nonlinearStoppedMessage,
    outOfSteps => l10n.nonlinearOutOfStepsMessage,
    notZero => l10n.nonlinearNotZeroMessage,
  };
}
