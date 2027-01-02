// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get ambiguousCommaError => 'Remove the comma or use a point';

  @override
  String get ambiguousCommaMessage =>
      'In numbers such as 1,000 the comma is ambiguous: remove it or use a point.';

  @override
  String get appName => 'Solvo';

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
  String get homeHistoryClearAction => 'Clear history';

  @override
  String get homeHistoryClearCancel => 'Cancel';

  @override
  String get homeHistoryClearConfirm => 'Clear';

  @override
  String get homeHistoryClearMessage =>
      'Your latest calculations will be deleted from this device. You can\'t undo this.';

  @override
  String get homeHistoryClearTitle => 'Clear the history?';

  @override
  String get homeHistoryEmpty => 'Your latest calculations will appear here.';

  @override
  String homeHistoryOpenAction(String tool) {
    return 'Open in $tool';
  }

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
  String get integralInaccurateRuleMessage =>
      'This rule is not accurate enough here. Try more intervals or the adaptive rule.';

  @override
  String get integralInaccurateTitle => 'This result may be wrong';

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
  String matrixCellLabel(int row, int column) {
    return 'Row $row, column $column';
  }

  @override
  String get matrixCharacteristicPolynomial => 'Characteristic polynomial';

  @override
  String matrixCholeskyDescription(String transpose) {
    return 'A = L · L$transpose, where L is lower triangular.';
  }

  @override
  String get matrixCholeskyMissingTitle => 'Cholesky unavailable';

  @override
  String get matrixCholeskyNotHermitian =>
      'It needs a Hermitian, positive-definite A. This A is not Hermitian.';

  @override
  String get matrixCholeskyNotPositive =>
      'It needs a symmetric, positive-definite A. This A is not positive definite.';

  @override
  String get matrixCholeskyNotPositiveComplex =>
      'It needs a Hermitian, positive-definite A. This A is not positive definite.';

  @override
  String get matrixCholeskyNotSymmetric =>
      'It needs a symmetric, positive-definite A. This A is not symmetric.';

  @override
  String get matrixDecompositionsTitle => 'Decompositions';

  @override
  String get matrixDescription =>
      'Rank, determinant, eigenvalues, LU, QR, SVD.';

  @override
  String get matrixDescriptionShort => 'Eigen, SVD, LU';

  @override
  String get matrixDeterminant => 'Determinant';

  @override
  String get matrixDiagonal => 'Diagonal';

  @override
  String get matrixDoneAction => 'Done';

  @override
  String get matrixEigenDecomposition => 'Eigen';

  @override
  String get matrixEigenDescription =>
      'A = V · D · V⁻¹, where D has the eigenvalues and the columns of V are the eigenvectors.';

  @override
  String get matrixEigenMissing =>
      'This matrix can\'t be diagonalized, because it doesn\'t have enough independent eigenvectors.';

  @override
  String get matrixEigenvaluesTitle => 'Eigenvalues';

  @override
  String get matrixEmptyMessage => 'Fill in the matrix and analyze it';

  @override
  String matrixFactorLabel(String name) {
    return 'Matrix $name';
  }

  @override
  String get matrixFormTitle => 'Matrix A';

  @override
  String get matrixHermitian => 'Hermitian';

  @override
  String get matrixInputHint =>
      'You can also type complex values, such as 3+2i.';

  @override
  String get matrixInvalidCell => 'Not a valid value';

  @override
  String get matrixInvalidMessage => 'Use values such as -2, 1/3 or 3+2i.';

  @override
  String get matrixInvalidTitle => 'Check the highlighted cells';

  @override
  String get matrixInverseMissing =>
      'A has no inverse, because its determinant is zero.';

  @override
  String get matrixInvertible => 'Invertible';

  @override
  String get matrixLuDescription =>
      'P · A = L · U, where P reorders the rows, L is lower triangular and U is upper triangular.';

  @override
  String get matrixNextCellAction => 'Next cell';

  @override
  String get matrixNo => 'No';

  @override
  String get matrixPreviousCellAction => 'Previous cell';

  @override
  String get matrixPropertiesTitle => 'Properties';

  @override
  String get matrixQrDescription =>
      'A = Q · R, where the columns of Q are orthonormal and R is upper triangular.';

  @override
  String get matrixRank => 'Rank';

  @override
  String get matrixRelatedTitle => 'Transpose and inverse';

  @override
  String get matrixSizeLabel => 'Size';

  @override
  String get matrixSubmitAction => 'Analyze';

  @override
  String matrixSvdDescription(String transpose) {
    return 'A = U · Σ · V$transpose, where the singular values are on the diagonal of Σ.';
  }

  @override
  String get matrixSymmetric => 'Symmetric';

  @override
  String get matrixTapHint =>
      'Tap a value to edit it. Complex values such as 3+2i work too.';

  @override
  String get matrixTitle => 'Matrix analysis';

  @override
  String get matrixTrace => 'Trace';

  @override
  String get matrixYes => 'Yes';

  @override
  String get nonlinearBisectionMethod => 'Bisection';

  @override
  String get nonlinearBrentMethod => 'Brent';

  @override
  String get nonlinearChordsMethod => 'Chords';

  @override
  String get nonlinearConvergenceLabel => 'Convergence';

  @override
  String get nonlinearDescription =>
      'Newton, Brent, bisection, secant and four more.';

  @override
  String get nonlinearDescriptionShort => '8 root finders';

  @override
  String get nonlinearEfficiencyLabel => 'Efficiency';

  @override
  String get nonlinearEmptyMessage => 'Enter an equation and where to start';

  @override
  String get nonlinearEquationLabel => 'Equation';

  @override
  String nonlinearGraphLabel(String function) {
    return 'Graph of $function with the steps of the method';
  }

  @override
  String nonlinearGraphRoot(String value) {
    return 'root ≈ $value';
  }

  @override
  String get nonlinearGuessesTitle => 'Guesses';

  @override
  String get nonlinearIntervalHint =>
      'Needs an interval where f(a) and f(b) have opposite signs.';

  @override
  String get nonlinearInvalidFunction => 'Not a valid function of x';

  @override
  String nonlinearInvalidMaxSteps(int max) {
    return 'From 1 to $max';
  }

  @override
  String get nonlinearInvalidNumber => 'Not a number';

  @override
  String get nonlinearInvalidTolerance => 'Not a positive number';

  @override
  String get nonlinearLowerBoundLabel => 'Lower bound a';

  @override
  String get nonlinearMaxStepsLabel => 'Max steps';

  @override
  String get nonlinearMethodTitle => 'Method';

  @override
  String get nonlinearNewtonMethod => 'Newton';

  @override
  String get nonlinearNoRootTitle => 'No root found';

  @override
  String get nonlinearNotZeroMessage =>
      'The method ended where the function jumps or goes to infinity, not where it is zero.';

  @override
  String get nonlinearOutOfStepsMessage =>
      'The method used all of its steps. Allow more of them, or start closer to the root.';

  @override
  String get nonlinearPointHint => 'Starts from a point close to the root.';

  @override
  String get nonlinearRegulaFalsiMethod => 'Regula falsi';

  @override
  String get nonlinearRiddersMethod => 'Ridders';

  @override
  String get nonlinearRootLabel => 'Root';

  @override
  String get nonlinearSameSignMessage =>
      'f(a) and f(b) have the same sign. Choose an interval where they have opposite signs.';

  @override
  String get nonlinearSameSignTitle => 'This interval may not contain a root';

  @override
  String get nonlinearSecantMethod => 'Secant';

  @override
  String nonlinearStartLabel(String name) {
    return 'Start $name';
  }

  @override
  String get nonlinearSteffensenMethod => 'Steffensen';

  @override
  String get nonlinearStepsLabel => 'Steps';

  @override
  String get nonlinearStoppedMessage =>
      'It reached a point where the function is undefined or flat. Try to start from somewhere else.';

  @override
  String get nonlinearStoppedTitle => 'The method had to stop';

  @override
  String get nonlinearSubmitAction => 'Find root';

  @override
  String get nonlinearTitle => 'Nonlinear equations';

  @override
  String get nonlinearToleranceLabel => 'Tolerance';

  @override
  String get nonlinearTwoPointsHint =>
      'Starts from two points close to the root.';

  @override
  String get nonlinearUpperBoundLabel => 'Upper bound b';

  @override
  String get plotAddAction => 'Add function';

  @override
  String get plotAddActionShort => 'Add';

  @override
  String get plotDescription => 'Plot, trace and compare several curves.';

  @override
  String get plotDescriptionShort => 'Trace curves';

  @override
  String get plotDoneAction => 'Done';

  @override
  String get plotEmptyMessage => 'Add a function to see its graph.';

  @override
  String plotFunctionLabel(int number) {
    return 'Function $number';
  }

  @override
  String plotFunctionsAction(int count) {
    return 'Functions ($count)';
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
  String plotLimitMessage(int count) {
    return 'You can plot up to $count functions.';
  }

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
  String get polynomialAnyDegree => 'Any';

  @override
  String get polynomialClearAction => 'Clear';

  @override
  String polynomialComplexCount(int count) {
    return '$count complex';
  }

  @override
  String get polynomialConstantLabel => 'Constant';

  @override
  String get polynomialCubic => 'Cubic';

  @override
  String get polynomialDegreeLabel => 'Degree';

  @override
  String get polynomialDerivativeLabel => 'Derivative';

  @override
  String get polynomialDescription =>
      'Roots up to degree 8, real or complex coefficients.';

  @override
  String get polynomialDescriptionShort => 'Up to degree 8';

  @override
  String get polynomialDiscriminantLabel => 'Discriminant';

  @override
  String get polynomialEmptyMessage => 'Enter the coefficients and solve';

  @override
  String get polynomialFactorsLabel => 'Factored form';

  @override
  String get polynomialFailedMessage =>
      'The coefficients are too large or too small to get accurate roots.';

  @override
  String get polynomialFailedTitle => 'This equation can\'t be solved';

  @override
  String polynomialGraphLabel(String equation) {
    return 'Graph of $equation';
  }

  @override
  String get polynomialGraphMissing =>
      'There is no graph for this equation: it needs real coefficients that are not too large.';

  @override
  String get polynomialInputHint =>
      'You can also type complex values, such as 3+2i.';

  @override
  String get polynomialInvalidCoefficient => 'Not a valid value';

  @override
  String get polynomialInvalidMessage =>
      'Use values such as -2, 1/3 or 3+2i. The first one can\'t be 0.';

  @override
  String get polynomialInvalidTitle => 'Check the highlighted coefficients';

  @override
  String get polynomialLinear => 'Linear';

  @override
  String get polynomialLowerDegreeAction => 'Lower the degree';

  @override
  String get polynomialNotDefined => 'Not defined';

  @override
  String get polynomialQuadratic => 'Quadratic';

  @override
  String get polynomialQuartic => 'Quartic';

  @override
  String get polynomialRaiseDegreeAction => 'Raise the degree';

  @override
  String polynomialRealCount(int count) {
    return '$count real';
  }

  @override
  String get polynomialRootsLabel => 'Roots';

  @override
  String get polynomialSubmitAction => 'Solve';

  @override
  String get polynomialTitle => 'Polynomial equations';

  @override
  String get solverTabNonlinear => 'Nonlinear';

  @override
  String get solverTabPolynomial => 'Polynomial';

  @override
  String get solverTabSystem => 'System';

  @override
  String get systemBackSubstitutionTitle => 'Back substitution';

  @override
  String get systemChangeHeader => 'Change';

  @override
  String get systemCholeskyFactorsTitle => 'Cholesky factors';

  @override
  String get systemDescription =>
      'Gauss, LU, Cholesky, Jacobi, Gauss–Seidel, SOR.';

  @override
  String get systemDescriptionShort => 'Direct, iterative';

  @override
  String get systemDirectLabel => 'Direct';

  @override
  String get systemDominantLabel => 'Diagonally dominant';

  @override
  String get systemEliminationTitle => 'After elimination';

  @override
  String get systemEmptyMessage => 'Solve the system to see its solution';

  @override
  String get systemFormTitle => 'Augmented matrix [A | b]';

  @override
  String systemGraphLabel(String first, String second) {
    return 'Graph of $first and $second, which cross at the solution';
  }

  @override
  String systemInvalidMaxSteps(int max) {
    return 'From 1 to $max';
  }

  @override
  String get systemInvalidRelaxation => 'Between 0 and 2';

  @override
  String get systemInvalidTolerance => 'Not a positive number';

  @override
  String get systemIterativeLabel => 'Iterative';

  @override
  String systemKnownValueLabel(int row) {
    return 'Known value $row';
  }

  @override
  String get systemLuFactorsTitle => 'LU factors';

  @override
  String get systemManySolutionsMessage =>
      'Some of the equations follow from the others, so they are not enough to find every unknown.';

  @override
  String get systemManySolutionsTitle => 'Infinitely many solutions';

  @override
  String get systemMaxStepsLabel => 'Max steps';

  @override
  String get systemMethodTitle => 'Method';

  @override
  String get systemNoSolutionMessage =>
      'The equations contradict each other, so no values can satisfy all of them.';

  @override
  String get systemNoSolutionTitle => 'No solution';

  @override
  String systemNotConvergedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The values still change after $count steps. Try a direct method.',
      one: 'The values still change after 1 step. Try a direct method.',
    );
    return '$_temp0';
  }

  @override
  String systemNotConvergedTitle(String method) {
    return '$method does not converge';
  }

  @override
  String get systemOneSolution => 'Exactly one';

  @override
  String get systemRelaxationLabel => 'Relaxation ω';

  @override
  String get systemResidualLabel => 'Residual ‖Ax − b‖';

  @override
  String systemRowOrder(String formula, String order) {
    return '$formula, with rows in the order $order';
  }

  @override
  String get systemSolutionTitle => 'Solution';

  @override
  String get systemSolutionsLabel => 'Solutions';

  @override
  String systemStartLabel(String name) {
    return 'Starting value of $name';
  }

  @override
  String get systemStartsLabel => 'Starting values';

  @override
  String get systemStepsLabel => 'Steps';

  @override
  String get systemStepsNote =>
      'It stops when no value changes by more than the tolerance.';

  @override
  String get systemSubmitAction => 'Solve';

  @override
  String get systemTitle => 'Systems of equations';

  @override
  String get systemToleranceLabel => 'Tolerance';

  @override
  String systemUnavailableTitle(String method) {
    return '$method unavailable';
  }

  @override
  String get systemWorkEmptyMessage => 'How the method gets there';

  @override
  String get systemZeroOnDiagonalMessage =>
      'It divides by the values on the diagonal of A, and one of them is zero. Reorder the equations, or choose a direct method.';
}
