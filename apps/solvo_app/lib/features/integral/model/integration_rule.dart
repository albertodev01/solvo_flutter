import 'package:solvo_app/l10n/generated/app_localizations.dart';

/// {@template integration_rule}
/// The ways to approximate an integral, in the order they are shown.
/// {@endtemplate}
enum IntegrationRule {
  /// Joins the points of the curve with parabolas.
  simpson,

  /// Adds rectangles as tall as the curve in the middle of each interval.
  midpoint,

  /// Joins the points of the curve with straight lines.
  trapezoid,

  /// Splits the intervals where the curve needs it, so it ignores how many
  /// the user asked for.
  adaptive;

  /// The localized name.
  String label(AppLocalizations l10n) => switch (this) {
    simpson => l10n.integralSimpsonRule,
    midpoint => l10n.integralMidpointRule,
    trapezoid => l10n.integralTrapezoidRule,
    adaptive => l10n.integralAdaptiveRule,
  };
}
