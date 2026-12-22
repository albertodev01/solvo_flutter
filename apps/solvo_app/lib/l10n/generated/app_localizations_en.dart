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
  String get groupExplore => 'Explore';

  @override
  String get groupOverview => 'Overview';

  @override
  String get groupSolve => 'Solve';

  @override
  String get homeEyebrow => 'Numerical analysis workbench';

  @override
  String get homeSubtitle =>
      'Solve equations and systems, plot functions, analyse matrices or evaluate integrals.';

  @override
  String get homeTitle => 'What would you like to explore?';

  @override
  String get homeToolsTitle => 'Tools';

  @override
  String get integralDescription =>
      'Simpson, midpoint, trapezoid and adaptive rules.';

  @override
  String get integralDescriptionShort => '4 quadrature rules';

  @override
  String get integralTitle => 'Definite integrals';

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
  String get plotDescription => 'Plot, trace and compare any number of curves.';

  @override
  String get plotDescriptionShort => 'Trace curves';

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
