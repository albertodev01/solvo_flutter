import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Extension method on [IntegrationRule].
extension IntegrationRuleExtension on IntegrationRule {
  /// The localized name.
  String label(AppLocalizations l10n) => switch (this) {
    IntegrationRule.simpson => l10n.integralSimpsonRule,
    IntegrationRule.midpoint => l10n.integralMidpointRule,
    IntegrationRule.trapezoid => l10n.integralTrapezoidRule,
    IntegrationRule.adaptive => l10n.integralAdaptiveRule,
  };
}
