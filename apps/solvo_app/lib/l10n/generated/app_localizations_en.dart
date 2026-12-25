// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Solvo';

  @override
  String get comingSoonMessage => 'We\'re still working on this tool.';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get destinationHome => 'Home';

  @override
  String get destinationIntegral => 'Integrals';

  @override
  String get destinationIntegralShort => 'Integral';

  @override
  String get destinationMatrix => 'Matrices';

  @override
  String get destinationMatrixShort => 'Matrix';

  @override
  String get destinationNonlinear => 'Nonlinear';

  @override
  String get destinationNonlinearShort => 'Roots';

  @override
  String get destinationPlot => 'Function plot';

  @override
  String get destinationPlotShort => 'Plot';

  @override
  String get destinationPolynomial => 'Polynomials';

  @override
  String get destinationPolynomialShort => 'Poly';

  @override
  String get destinationSystem => 'Linear systems';

  @override
  String get destinationSystemShort => 'Systems';

  @override
  String get errorPageAction => 'Go to Home';

  @override
  String get errorPageMessage =>
      'The link may be wrong, or the page may have moved.';

  @override
  String get errorPageTitle => 'Page not found';

  @override
  String get graphResetAction => 'Reset view';

  @override
  String get graphZoomInAction => 'Zoom in';

  @override
  String get graphZoomOutAction => 'Zoom out';

  @override
  String get groupExplore => 'Explore';

  @override
  String get groupOverview => 'Overview';

  @override
  String get groupSolve => 'Solve';

  @override
  String get homeHistoryEmpty => 'Your latest calculations will appear here.';

  @override
  String get homeHistoryTitle => 'History';

  @override
  String get homeToolsTitle => 'Tools';

  @override
  String get integralAdaptiveRule => 'Adaptive';

  @override
  String get integralDescription =>
      'Simpson, midpoint, trapezoid and adaptive rules.';

  @override
  String get integralDescriptionShort => '4 quadrature rules';

  @override
  String get integralEmptyMessage => 'Enter a function and its bounds';

  @override
  String get integralFunctionHint => 'x * sin(x)';

  @override
  String get integralFunctionLabel => 'Integrand';

  @override
  String integralGapHeader(String rule) {
    return 'Gap to $rule';
  }

  @override
  String integralGraphLabel(String function) {
    return 'Graph of $function with the area of the integral';
  }

  @override
  String get integralInaccurateMessage =>
      'The function may be undefined between the bounds, or change too quickly.';

  @override
  String get integralInaccurateTitle => 'These results may be wrong';

  @override
  String get integralIntervalsLabel => 'Intervals n';

  @override
  String get integralInvalidBound => 'Not a number';

  @override
  String get integralInvalidFunction => 'Not a valid function of x';

  @override
  String get integralLowerBoundLabel => 'Lower bound a';

  @override
  String get integralMidpointRule => 'Midpoint';

  @override
  String get integralResultHeader => 'Result';

  @override
  String integralResultLabel(String function, String lower, String upper) {
    return '∫ $function dx from $lower to $upper';
  }

  @override
  String get integralRuleTitle => 'Rule';

  @override
  String integralSelectedRule(String rule) {
    return '$rule (selected)';
  }

  @override
  String get integralSimpsonRule => 'Simpson';

  @override
  String get integralSubmitAction => 'Integrate';

  @override
  String get integralTitle => 'Definite integral';

  @override
  String get integralTrapezoidRule => 'Trapezoid';

  @override
  String get integralUpperBoundLabel => 'Upper bound b';

  @override
  String get matrixDescription =>
      'Rank, determinant, eigenvalues, LU, QR, SVD.';

  @override
  String get matrixDescriptionShort => 'Eigen, SVD, LU';

  @override
  String get matrixTitle => 'Matrix analysis';

  @override
  String get nonlinearDescription =>
      'Newton, Brent, bisection, secant and four more.';

  @override
  String get nonlinearDescriptionShort => '8 root finders';

  @override
  String get nonlinearTitle => 'Nonlinear equations';

  @override
  String get plotAddAction => 'Add function';

  @override
  String get plotAddActionShort => 'Add';

  @override
  String get plotDescription => 'Plot, trace and compare any number of curves.';

  @override
  String get plotDescriptionShort => 'Trace curves';

  @override
  String get plotEmptyMessage => 'Add a function to see its graph.';

  @override
  String plotFunctionLabel(int number) {
    return 'Function $number';
  }

  @override
  String get plotFunctionsTitle => 'Functions';

  @override
  String plotGraphLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Graph of $count functions',
      one: 'Graph of 1 function',
      zero: 'Empty graph',
    );
    return '$_temp0';
  }

  @override
  String plotHideAction(int number) {
    return 'Hide function $number';
  }

  @override
  String get plotInvalidFunction => 'Not a valid function of x';

  @override
  String get plotNewFunctionHint => 'type a function';

  @override
  String get plotNewFunctionLabel => 'New function';

  @override
  String plotRemoveAction(int number) {
    return 'Remove function $number';
  }

  @override
  String plotShowAction(int number) {
    return 'Show function $number';
  }

  @override
  String get plotTitle => 'Function plot';

  @override
  String get polynomialDescription =>
      'Roots of any degree, real or complex coefficients.';

  @override
  String get polynomialDescriptionShort => 'Any degree';

  @override
  String get polynomialTitle => 'Polynomial equations';

  @override
  String get solverTabNonlinear => 'Nonlinear';

  @override
  String get solverTabPolynomial => 'Polynomial';

  @override
  String get solverTabSystem => 'System';

  @override
  String get systemDescription =>
      'Gauss, LU, Cholesky, Jacobi, Gauss–Seidel, SOR.';

  @override
  String get systemDescriptionShort => 'Direct, iterative';

  @override
  String get systemTitle => 'Systems of equations';
}
