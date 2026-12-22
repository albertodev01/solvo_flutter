import 'package:solvo_app/features/app/router/routes.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template destination_group}
/// How destinations are grouped in the navigation.
/// {@endtemplate}
enum DestinationGroup {
  /// The home page.
  overview,

  /// The tools that solve equations.
  solve,

  /// The tools that plot, analyse and integrate.
  explore;

  /// The localized name of the group.
  String label(AppLocalizations l10n) => switch (this) {
    overview => l10n.groupOverview,
    solve => l10n.groupSolve,
    explore => l10n.groupExplore,
  };
}

/// {@template app_destination}
/// The places the navigation leads to.
///
/// The router has one branch for each value, in the same order.
/// {@endtemplate}
enum AppDestination {
  /// The home page.
  home(
    path: homePagePath,
    icon: SolvoIcons.home,
    group: DestinationGroup.overview,
  ),

  /// Polynomial equations.
  polynomial(
    path: polynomialPagePath,
    icon: SolvoIcons.polynomial,
    group: DestinationGroup.solve,
  ),

  /// Nonlinear equations.
  nonlinear(
    path: nonlinearPagePath,
    icon: SolvoIcons.nonlinear,
    group: DestinationGroup.solve,
  ),

  /// Systems of linear equations.
  system(
    path: systemPagePath,
    icon: SolvoIcons.system,
    group: DestinationGroup.solve,
  ),

  /// Function plot.
  plot(
    path: plotPagePath,
    icon: SolvoIcons.plot,
    group: DestinationGroup.explore,
  ),

  /// Matrix analysis.
  matrix(
    path: matrixPagePath,
    icon: SolvoIcons.matrix,
    group: DestinationGroup.explore,
  ),

  /// Definite integrals.
  integral(
    path: integralPagePath,
    icon: SolvoIcons.integral,
    group: DestinationGroup.explore,
  );

  /// {@macro app_destination}
  new({
    required this.path,
    required this.icon,
    required this.group,
  });

  /// The path of the page.
  final String path;

  /// The icon shown in the navigation.
  final SolvoIcons icon;

  /// {@macro destination_group}
  final DestinationGroup group;

  /// The destinations that belong to [group].
  static List<AppDestination> inGroup(DestinationGroup group) {
    return values.where((value) => value.group == group).toList();
  }

  /// The localized name.
  String label(AppLocalizations l10n) => switch (this) {
    home => l10n.destinationHome,
    polynomial => l10n.destinationPolynomial,
    nonlinear => l10n.destinationNonlinear,
    system => l10n.destinationSystem,
    plot => l10n.destinationPlot,
    matrix => l10n.destinationMatrix,
    integral => l10n.destinationIntegral,
  };

  /// The localized name where space is tight.
  String shortLabel(AppLocalizations l10n) => switch (this) {
    home => l10n.destinationHome,
    polynomial => l10n.destinationPolynomialShort,
    nonlinear => l10n.destinationNonlinearShort,
    system => l10n.destinationSystemShort,
    plot => l10n.destinationPlotShort,
    matrix => l10n.destinationMatrixShort,
    integral => l10n.destinationIntegralShort,
  };

  /// The localized title of the page.
  String title(AppLocalizations l10n) => switch (this) {
    home => l10n.homeTitle,
    polynomial => l10n.polynomialTitle,
    nonlinear => l10n.nonlinearTitle,
    system => l10n.systemTitle,
    plot => l10n.plotTitle,
    matrix => l10n.matrixTitle,
    integral => l10n.integralTitle,
  };
}
