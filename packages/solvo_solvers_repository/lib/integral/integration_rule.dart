/// {@template integration_rule}
/// The ways to approximate an integral, in the order they are shown.
///
/// The names are in the saved calculations: changing them loses the choice.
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
  adaptive,
}
