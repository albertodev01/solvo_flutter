import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Extension methods on [RootMethod].
extension RootMethodExtension on RootMethod {
  /// The localized name.
  String label(AppLocalizations l10n) => switch (this) {
    RootMethod.newton => l10n.nonlinearNewtonMethod,
    RootMethod.secant => l10n.nonlinearSecantMethod,
    RootMethod.steffensen => l10n.nonlinearSteffensenMethod,
    RootMethod.bisection => l10n.nonlinearBisectionMethod,
    RootMethod.brent => l10n.nonlinearBrentMethod,
    RootMethod.regulaFalsi => l10n.nonlinearRegulaFalsiMethod,
    RootMethod.chords => l10n.nonlinearChordsMethod,
    RootMethod.ridders => l10n.nonlinearRiddersMethod,
  };

  /// What the method needs to start.
  String hint(AppLocalizations l10n) {
    if (needsInterval) {
      return l10n.nonlinearIntervalHint;
    }
    return hasTwoStarts ? l10n.nonlinearTwoPointsHint : l10n.nonlinearPointHint;
  }

  /// The localized names of the fields with the starting points.
  List<String> startLabels(AppLocalizations l10n) {
    return needsInterval
        ? [l10n.nonlinearLowerBoundLabel, l10n.nonlinearUpperBoundLabel]
        : startNames.map(l10n.nonlinearStartLabel).toList();
  }
}
