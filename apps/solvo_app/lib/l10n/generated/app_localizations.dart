// coverage:ignore-file
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// Error below a field with a number such as 1,000, whose comma could separate either the thousands or the decimals. The field can be narrow
  ///
  /// In en, this message translates to:
  /// **'Remove the comma or use a point'**
  String get ambiguousCommaError;

  /// Explains how to fix the highlighted cells when some have a number such as 1,000, whose comma could separate either the thousands or the decimals
  ///
  /// In en, this message translates to:
  /// **'In numbers such as 1,000 the comma is ambiguous: remove it or use a point.'**
  String get ambiguousCommaMessage;

  /// The name of the app
  ///
  /// In en, this message translates to:
  /// **'Solvo'**
  String get appName;

  /// What screen readers announce for the toggle between the light and the dark theme
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// Name of the home page in the navigation
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get destinationHome;

  /// Name of the definite integrals tool in the navigation and on its home card
  ///
  /// In en, this message translates to:
  /// **'Integrals'**
  String get destinationIntegral;

  /// Name of the definite integrals tool where space is tight, at most about 9 characters
  ///
  /// In en, this message translates to:
  /// **'Integral'**
  String get destinationIntegralShort;

  /// Name of the matrix analysis tool in the navigation and on its home card
  ///
  /// In en, this message translates to:
  /// **'Matrices'**
  String get destinationMatrix;

  /// Name of the matrix analysis tool where space is tight, at most about 9 characters
  ///
  /// In en, this message translates to:
  /// **'Matrix'**
  String get destinationMatrixShort;

  /// Name of the nonlinear equations tool in the navigation and on its home card
  ///
  /// In en, this message translates to:
  /// **'Nonlinear'**
  String get destinationNonlinear;

  /// Name of the nonlinear equations tool where space is tight, at most about 9 characters
  ///
  /// In en, this message translates to:
  /// **'Roots'**
  String get destinationNonlinearShort;

  /// Name of the function plot tool in the navigation and on its home card
  ///
  /// In en, this message translates to:
  /// **'Function plot'**
  String get destinationPlot;

  /// Name of the function plot tool where space is tight, at most about 9 characters
  ///
  /// In en, this message translates to:
  /// **'Plot'**
  String get destinationPlotShort;

  /// Name of the polynomial equations tool in the navigation and on its home card
  ///
  /// In en, this message translates to:
  /// **'Polynomials'**
  String get destinationPolynomial;

  /// Name of the polynomial equations tool where space is tight, at most about 9 characters
  ///
  /// In en, this message translates to:
  /// **'Poly'**
  String get destinationPolynomialShort;

  /// Name of the systems of equations tool in the navigation and on its home card
  ///
  /// In en, this message translates to:
  /// **'Linear systems'**
  String get destinationSystem;

  /// Name of the systems of equations tool where space is tight, at most about 9 characters
  ///
  /// In en, this message translates to:
  /// **'Systems'**
  String get destinationSystemShort;

  /// Button that leaves the page shown for an unknown link
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get errorPageAction;

  /// Explanation on the page shown for an unknown link
  ///
  /// In en, this message translates to:
  /// **'The link may be wrong, or the page may have moved.'**
  String get errorPageMessage;

  /// Title of the page shown for an unknown link
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get errorPageTitle;

  /// Button that resets panning and zooming of a graph
  ///
  /// In en, this message translates to:
  /// **'Reset view'**
  String get graphResetAction;

  /// Button that zooms in a graph
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get graphZoomInAction;

  /// Button that zooms out a graph
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get graphZoomOutAction;

  /// Group of the tools that plot functions, analyse matrices and evaluate integrals
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get groupExplore;

  /// Group of the home page in the navigation
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get groupOverview;

  /// Group of the tools that solve equations; also the name of their tab on phones
  ///
  /// In en, this message translates to:
  /// **'Solve'**
  String get groupSolve;

  /// Button beside the title of the history that deletes it, after a confirmation
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get homeHistoryClearAction;

  /// Button that closes the confirmation and keeps the history
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get homeHistoryClearCancel;

  /// Button of the confirmation that deletes the history
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get homeHistoryClearConfirm;

  /// Content of the confirmation shown before deleting the history
  ///
  /// In en, this message translates to:
  /// **'Your latest calculations will be deleted from this device. You can\'t undo this.'**
  String get homeHistoryClearMessage;

  /// Title of the confirmation shown before deleting the history
  ///
  /// In en, this message translates to:
  /// **'Clear the history?'**
  String get homeHistoryClearTitle;

  /// Shown on the home page in place of the history when there are no calculations yet
  ///
  /// In en, this message translates to:
  /// **'Your latest calculations will appear here.'**
  String get homeHistoryEmpty;

  /// Tooltip of the button that opens a past calculation in the tool that made it
  ///
  /// In en, this message translates to:
  /// **'Open in {tool}'**
  String homeHistoryOpenAction(String tool);

  /// Heading above the most recent calculations on the home page
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get homeHistoryTitle;

  /// Heading above the cards of the tools on the home page
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get homeToolsTitle;

  /// Name of the adaptive quadrature rule
  ///
  /// In en, this message translates to:
  /// **'Adaptive'**
  String get integralAdaptiveRule;

  /// Description of the integrals tool on its home card
  ///
  /// In en, this message translates to:
  /// **'Simpson, midpoint, trapezoid and adaptive rules.'**
  String get integralDescription;

  /// Description of the integrals tool on its home card, on phones
  ///
  /// In en, this message translates to:
  /// **'4 quadrature rules'**
  String get integralDescriptionShort;

  /// Shown in place of the result before the first calculation
  ///
  /// In en, this message translates to:
  /// **'Enter a function and its bounds'**
  String get integralEmptyMessage;

  /// Example inside the empty field of the function to integrate
  ///
  /// In en, this message translates to:
  /// **'x * sin(x)'**
  String get integralFunctionHint;

  /// Label of the field of the function to integrate
  ///
  /// In en, this message translates to:
  /// **'Integrand'**
  String get integralFunctionLabel;

  /// Header of the column with the difference between each result and the one of the selected rule
  ///
  /// In en, this message translates to:
  /// **'Gap to {rule}'**
  String integralGapHeader(String rule);

  /// What screen readers announce for the graph of the integrals page
  ///
  /// In en, this message translates to:
  /// **'Graph of {function} with the area of the integral'**
  String integralGraphLabel(String function);

  /// Explains why no rule can be trusted for an integral
  ///
  /// In en, this message translates to:
  /// **'The function may be undefined between the bounds, or change too quickly.'**
  String get integralInaccurateMessage;

  /// Explains what to do when only the selected rule is far from the result of an integral
  ///
  /// In en, this message translates to:
  /// **'This rule is not accurate enough here. Try more intervals or the adaptive rule.'**
  String get integralInaccurateRuleMessage;

  /// Title of the warning shown when the result of an integral may be wrong
  ///
  /// In en, this message translates to:
  /// **'This result may be wrong'**
  String get integralInaccurateTitle;

  /// Label of the slider with the number of intervals
  ///
  /// In en, this message translates to:
  /// **'Intervals n'**
  String get integralIntervalsLabel;

  /// Shown below a bound that cannot be read
  ///
  /// In en, this message translates to:
  /// **'Not a number'**
  String get integralInvalidBound;

  /// Shown below the function to integrate when it cannot be read
  ///
  /// In en, this message translates to:
  /// **'Not a valid function of x'**
  String get integralInvalidFunction;

  /// Label of the field of the lower bound
  ///
  /// In en, this message translates to:
  /// **'Lower bound a'**
  String get integralLowerBoundLabel;

  /// Name of the midpoint quadrature rule
  ///
  /// In en, this message translates to:
  /// **'Midpoint'**
  String get integralMidpointRule;

  /// Header of the column with the result of each rule
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get integralResultHeader;

  /// The integral, above its result
  ///
  /// In en, this message translates to:
  /// **'∫ {function} dx from {lower} to {upper}'**
  String integralResultLabel(String function, String lower, String upper);

  /// Heading of the choice of the quadrature rule, and header of the column with their names
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get integralRuleTitle;

  /// Name of the selected rule in the table that compares them
  ///
  /// In en, this message translates to:
  /// **'{rule} (selected)'**
  String integralSelectedRule(String rule);

  /// Name of Simpson's quadrature rule
  ///
  /// In en, this message translates to:
  /// **'Simpson'**
  String get integralSimpsonRule;

  /// Button that calculates the integral
  ///
  /// In en, this message translates to:
  /// **'Integrate'**
  String get integralSubmitAction;

  /// Title of the integrals page
  ///
  /// In en, this message translates to:
  /// **'Definite integral'**
  String get integralTitle;

  /// Name of the trapezoidal quadrature rule
  ///
  /// In en, this message translates to:
  /// **'Trapezoid'**
  String get integralTrapezoidRule;

  /// Label of the field of the upper bound
  ///
  /// In en, this message translates to:
  /// **'Upper bound b'**
  String get integralUpperBoundLabel;

  /// Name of a cell of the matrix, read by screen readers and shown while editing it on phones
  ///
  /// In en, this message translates to:
  /// **'Row {row}, column {column}'**
  String matrixCellLabel(int row, int column);

  /// Label above the characteristic polynomial
  ///
  /// In en, this message translates to:
  /// **'Characteristic polynomial'**
  String get matrixCharacteristicPolynomial;

  /// What the factors of the Cholesky decomposition are. The placeholder is the symbol of the transpose
  ///
  /// In en, this message translates to:
  /// **'A = L · L{transpose}, where L is lower triangular.'**
  String matrixCholeskyDescription(String transpose);

  /// Title of the warning shown when the matrix has no Cholesky decomposition
  ///
  /// In en, this message translates to:
  /// **'Cholesky unavailable'**
  String get matrixCholeskyMissingTitle;

  /// Why a matrix with complex values that isn't Hermitian has no Cholesky decomposition
  ///
  /// In en, this message translates to:
  /// **'It needs a Hermitian, positive-definite A. This A is not Hermitian.'**
  String get matrixCholeskyNotHermitian;

  /// Why a symmetric matrix with real values has no Cholesky decomposition
  ///
  /// In en, this message translates to:
  /// **'It needs a symmetric, positive-definite A. This A is not positive definite.'**
  String get matrixCholeskyNotPositive;

  /// Why a Hermitian matrix with complex values has no Cholesky decomposition
  ///
  /// In en, this message translates to:
  /// **'It needs a Hermitian, positive-definite A. This A is not positive definite.'**
  String get matrixCholeskyNotPositiveComplex;

  /// Why a matrix with real values that isn't symmetric has no Cholesky decomposition
  ///
  /// In en, this message translates to:
  /// **'It needs a symmetric, positive-definite A. This A is not symmetric.'**
  String get matrixCholeskyNotSymmetric;

  /// Title of the section with the decompositions of the matrix
  ///
  /// In en, this message translates to:
  /// **'Decompositions'**
  String get matrixDecompositionsTitle;

  /// Description of the matrices tool on its home card
  ///
  /// In en, this message translates to:
  /// **'Rank, determinant, eigenvalues, LU, QR, SVD.'**
  String get matrixDescription;

  /// Description of the matrices tool on its home card, on phones
  ///
  /// In en, this message translates to:
  /// **'Eigen, SVD, LU'**
  String get matrixDescriptionShort;

  /// Label of the determinant
  ///
  /// In en, this message translates to:
  /// **'Determinant'**
  String get matrixDeterminant;

  /// Label that says whether the matrix is diagonal, followed by yes or no
  ///
  /// In en, this message translates to:
  /// **'Diagonal'**
  String get matrixDiagonal;

  /// Button that stops editing a cell on phones
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get matrixDoneAction;

  /// Short name of the eigendecomposition, on a tab
  ///
  /// In en, this message translates to:
  /// **'Eigen'**
  String get matrixEigenDecomposition;

  /// What the factors of the eigendecomposition are
  ///
  /// In en, this message translates to:
  /// **'A = V · D · V⁻¹, where D has the eigenvalues and the columns of V are the eigenvectors.'**
  String get matrixEigenDescription;

  /// Why the matrix has no eigendecomposition
  ///
  /// In en, this message translates to:
  /// **'This matrix can\'t be diagonalized, because it doesn\'t have enough independent eigenvectors.'**
  String get matrixEigenMissing;

  /// Title above the eigenvalues
  ///
  /// In en, this message translates to:
  /// **'Eigenvalues'**
  String get matrixEigenvaluesTitle;

  /// Shown in place of the results before the first analysis
  ///
  /// In en, this message translates to:
  /// **'Fill in the matrix and analyze it'**
  String get matrixEmptyMessage;

  /// Name of a calculated matrix, for screen readers
  ///
  /// In en, this message translates to:
  /// **'Matrix {name}'**
  String matrixFactorLabel(String name);

  /// Title of the section where the matrix is typed
  ///
  /// In en, this message translates to:
  /// **'Matrix A'**
  String get matrixFormTitle;

  /// Label that says whether a complex matrix is Hermitian, followed by yes or no
  ///
  /// In en, this message translates to:
  /// **'Hermitian'**
  String get matrixHermitian;

  /// Below the cells of the matrix
  ///
  /// In en, this message translates to:
  /// **'You can also type complex values, such as 3+2i.'**
  String get matrixInputHint;

  /// Error of a single cell, only for screen readers
  ///
  /// In en, this message translates to:
  /// **'Not a valid value'**
  String get matrixInvalidCell;

  /// What the cells accept, below matrixInvalidTitle
  ///
  /// In en, this message translates to:
  /// **'Use values such as -2, 1/3 or 3+2i.'**
  String get matrixInvalidMessage;

  /// Shown when some cells can't be read
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted cells'**
  String get matrixInvalidTitle;

  /// Shown in place of the inverse matrix
  ///
  /// In en, this message translates to:
  /// **'A has no inverse, because its determinant is zero.'**
  String get matrixInverseMissing;

  /// Label that says whether the matrix has an inverse, followed by yes or no
  ///
  /// In en, this message translates to:
  /// **'Invertible'**
  String get matrixInvertible;

  /// What the factors of the LU decomposition are
  ///
  /// In en, this message translates to:
  /// **'P · A = L · U, where P reorders the rows, L is lower triangular and U is upper triangular.'**
  String get matrixLuDescription;

  /// Button that moves to the next cell on phones
  ///
  /// In en, this message translates to:
  /// **'Next cell'**
  String get matrixNextCellAction;

  /// The matrix doesn't have the property above
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get matrixNo;

  /// Button that moves to the previous cell on phones
  ///
  /// In en, this message translates to:
  /// **'Previous cell'**
  String get matrixPreviousCellAction;

  /// Title of the section with the properties of the matrix
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get matrixPropertiesTitle;

  /// What the factors of the QR decomposition are
  ///
  /// In en, this message translates to:
  /// **'A = Q · R, where the columns of Q are orthonormal and R is upper triangular.'**
  String get matrixQrDescription;

  /// Label of the rank
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get matrixRank;

  /// Title of the section with the transpose and the inverse of the matrix
  ///
  /// In en, this message translates to:
  /// **'Transpose and inverse'**
  String get matrixRelatedTitle;

  /// Name of the control that changes the number of rows and columns, for screen readers
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get matrixSizeLabel;

  /// Button that starts the analysis of the matrix
  ///
  /// In en, this message translates to:
  /// **'Analyze'**
  String get matrixSubmitAction;

  /// What the factors of the singular value decomposition are. The placeholder is the symbol of the transpose
  ///
  /// In en, this message translates to:
  /// **'A = U · Σ · V{transpose}, where the singular values are on the diagonal of Σ.'**
  String matrixSvdDescription(String transpose);

  /// Label that says whether the matrix is symmetric, followed by yes or no
  ///
  /// In en, this message translates to:
  /// **'Symmetric'**
  String get matrixSymmetric;

  /// Below the cells of the matrix, on phones
  ///
  /// In en, this message translates to:
  /// **'Tap a value to edit it. Complex values such as 3+2i work too.'**
  String get matrixTapHint;

  /// Title of the matrices page
  ///
  /// In en, this message translates to:
  /// **'Matrix analysis'**
  String get matrixTitle;

  /// Label of the trace
  ///
  /// In en, this message translates to:
  /// **'Trace'**
  String get matrixTrace;

  /// The matrix has the property above
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get matrixYes;

  /// Name of the bisection method
  ///
  /// In en, this message translates to:
  /// **'Bisection'**
  String get nonlinearBisectionMethod;

  /// Name of Brent's method
  ///
  /// In en, this message translates to:
  /// **'Brent'**
  String get nonlinearBrentMethod;

  /// Name of the chords method
  ///
  /// In en, this message translates to:
  /// **'Chords'**
  String get nonlinearChordsMethod;

  /// Label of the estimated order of convergence of the method
  ///
  /// In en, this message translates to:
  /// **'Convergence'**
  String get nonlinearConvergenceLabel;

  /// Description of the nonlinear equations tool on its home card
  ///
  /// In en, this message translates to:
  /// **'Newton, Brent, bisection, secant and four more.'**
  String get nonlinearDescription;

  /// Description of the nonlinear equations tool on its home card, on phones
  ///
  /// In en, this message translates to:
  /// **'8 root finders'**
  String get nonlinearDescriptionShort;

  /// Label of the efficiency index of the method
  ///
  /// In en, this message translates to:
  /// **'Efficiency'**
  String get nonlinearEfficiencyLabel;

  /// Shown in place of the root before the first calculation
  ///
  /// In en, this message translates to:
  /// **'Enter an equation and where to start'**
  String get nonlinearEmptyMessage;

  /// Label of the field of the equation to solve
  ///
  /// In en, this message translates to:
  /// **'Equation'**
  String get nonlinearEquationLabel;

  /// What screen readers announce for the graph of the nonlinear equations page
  ///
  /// In en, this message translates to:
  /// **'Graph of {function} with the steps of the method'**
  String nonlinearGraphLabel(String function);

  /// Label of the root on the graph
  ///
  /// In en, this message translates to:
  /// **'root ≈ {value}'**
  String nonlinearGraphRoot(String value);

  /// Title of the table with the guesses of the method, on phones
  ///
  /// In en, this message translates to:
  /// **'Guesses'**
  String get nonlinearGuessesTitle;

  /// What the methods that start from an interval need
  ///
  /// In en, this message translates to:
  /// **'Needs an interval where f(a) and f(b) have opposite signs.'**
  String get nonlinearIntervalHint;

  /// Shown below the equation when it cannot be read
  ///
  /// In en, this message translates to:
  /// **'Not a valid function of x'**
  String get nonlinearInvalidFunction;

  /// Shown below the largest number of steps when it is not valid
  ///
  /// In en, this message translates to:
  /// **'From 1 to {max}'**
  String nonlinearInvalidMaxSteps(int max);

  /// Shown below a starting point that cannot be read
  ///
  /// In en, this message translates to:
  /// **'Not a number'**
  String get nonlinearInvalidNumber;

  /// Shown below the tolerance when it is not valid
  ///
  /// In en, this message translates to:
  /// **'Not a positive number'**
  String get nonlinearInvalidTolerance;

  /// Label of the field where the interval starts
  ///
  /// In en, this message translates to:
  /// **'Lower bound a'**
  String get nonlinearLowerBoundLabel;

  /// Label of the field of the largest number of steps
  ///
  /// In en, this message translates to:
  /// **'Max steps'**
  String get nonlinearMaxStepsLabel;

  /// Heading of the choice of the method
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get nonlinearMethodTitle;

  /// Name of Newton's method
  ///
  /// In en, this message translates to:
  /// **'Newton'**
  String get nonlinearNewtonMethod;

  /// Title of the warning shown when the method doesn't end at a root
  ///
  /// In en, this message translates to:
  /// **'No root found'**
  String get nonlinearNoRootTitle;

  /// Explains that the guesses converge to a point that is not a root
  ///
  /// In en, this message translates to:
  /// **'The method ended where the function jumps or goes to infinity, not where it is zero.'**
  String get nonlinearNotZeroMessage;

  /// Explains that the method did not converge
  ///
  /// In en, this message translates to:
  /// **'The method used all of its steps. Allow more of them, or start closer to the root.'**
  String get nonlinearOutOfStepsMessage;

  /// What the methods that start from one point need
  ///
  /// In en, this message translates to:
  /// **'Starts from a point close to the root.'**
  String get nonlinearPointHint;

  /// Name of the regula falsi method
  ///
  /// In en, this message translates to:
  /// **'Regula falsi'**
  String get nonlinearRegulaFalsiMethod;

  /// Name of Ridders' method
  ///
  /// In en, this message translates to:
  /// **'Ridders'**
  String get nonlinearRiddersMethod;

  /// Label of the root that was found
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get nonlinearRootLabel;

  /// Explains that the interval is not valid for the method
  ///
  /// In en, this message translates to:
  /// **'f(a) and f(b) have the same sign. Choose an interval where they have opposite signs.'**
  String get nonlinearSameSignMessage;

  /// Title of the warning shown when the interval is not valid for the method
  ///
  /// In en, this message translates to:
  /// **'This interval may not contain a root'**
  String get nonlinearSameSignTitle;

  /// Name of the secant method
  ///
  /// In en, this message translates to:
  /// **'Secant'**
  String get nonlinearSecantMethod;

  /// Label of the field of a starting point
  ///
  /// In en, this message translates to:
  /// **'Start {name}'**
  String nonlinearStartLabel(String name);

  /// Name of Steffensen's method
  ///
  /// In en, this message translates to:
  /// **'Steffensen'**
  String get nonlinearSteffensenMethod;

  /// Label of the number of steps that the method made
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get nonlinearStepsLabel;

  /// Explains that the method cannot continue from a point
  ///
  /// In en, this message translates to:
  /// **'It reached a point where the function is undefined or flat. Try to start from somewhere else.'**
  String get nonlinearStoppedMessage;

  /// Title of the warning shown when the method cannot continue
  ///
  /// In en, this message translates to:
  /// **'The method had to stop'**
  String get nonlinearStoppedTitle;

  /// Button that looks for the root
  ///
  /// In en, this message translates to:
  /// **'Find root'**
  String get nonlinearSubmitAction;

  /// Title of the nonlinear equations page
  ///
  /// In en, this message translates to:
  /// **'Nonlinear equations'**
  String get nonlinearTitle;

  /// Label of the field of the tolerance
  ///
  /// In en, this message translates to:
  /// **'Tolerance'**
  String get nonlinearToleranceLabel;

  /// What the methods that start from two points need
  ///
  /// In en, this message translates to:
  /// **'Starts from two points close to the root.'**
  String get nonlinearTwoPointsHint;

  /// Label of the field where the interval ends
  ///
  /// In en, this message translates to:
  /// **'Upper bound b'**
  String get nonlinearUpperBoundLabel;

  /// Button that adds the typed function to the plot or, on phones and tablets, opens the panel to type the first one
  ///
  /// In en, this message translates to:
  /// **'Add function'**
  String get plotAddAction;

  /// Button that adds an empty function to the plot, on phones and tablets
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get plotAddActionShort;

  /// Description of the function plot tool on its home card
  ///
  /// In en, this message translates to:
  /// **'Plot, trace and compare several curves.'**
  String get plotDescription;

  /// Description of the function plot tool on its home card, on phones
  ///
  /// In en, this message translates to:
  /// **'Trace curves'**
  String get plotDescriptionShort;

  /// Button that closes the panel with the functions, on phones and tablets
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get plotDoneAction;

  /// Shown in place of the functions of the plot when there are none
  ///
  /// In en, this message translates to:
  /// **'Add a function to see its graph.'**
  String get plotEmptyMessage;

  /// What screen readers announce for the field of a function
  ///
  /// In en, this message translates to:
  /// **'Function {number}'**
  String plotFunctionLabel(int number);

  /// Button that opens the panel with the functions, on phones and tablets
  ///
  /// In en, this message translates to:
  /// **'Functions ({count})'**
  String plotFunctionsAction(int count);

  /// Heading above the functions of the plot
  ///
  /// In en, this message translates to:
  /// **'Functions'**
  String get plotFunctionsTitle;

  /// What screen readers announce for the graph of the plot page
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Empty graph} one{Graph of 1 function} other{Graph of {count} functions}}'**
  String plotGraphLabel(int count);

  /// Button that hides the curve of a function
  ///
  /// In en, this message translates to:
  /// **'Hide function {number}'**
  String plotHideAction(int number);

  /// Shown below a function that cannot be read
  ///
  /// In en, this message translates to:
  /// **'Not a valid function of x'**
  String get plotInvalidFunction;

  /// Shown below the functions of the plot when no more can be added
  ///
  /// In en, this message translates to:
  /// **'You can plot up to {count} functions.'**
  String plotLimitMessage(int count);

  /// Hint inside the empty field for a new function
  ///
  /// In en, this message translates to:
  /// **'type a function'**
  String get plotNewFunctionHint;

  /// What screen readers announce for the field of a new function
  ///
  /// In en, this message translates to:
  /// **'New function'**
  String get plotNewFunctionLabel;

  /// Button that removes a function from the plot
  ///
  /// In en, this message translates to:
  /// **'Remove function {number}'**
  String plotRemoveAction(int number);

  /// Button that shows the curve of a hidden function
  ///
  /// In en, this message translates to:
  /// **'Show function {number}'**
  String plotShowAction(int number);

  /// Title of the function plot page
  ///
  /// In en, this message translates to:
  /// **'Function plot'**
  String get plotTitle;

  /// Option for the degree of the equation: the user picks any number
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get polynomialAnyDegree;

  /// Button that empties the coefficients
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get polynomialClearAction;

  /// How many roots are complex, such as '4 complex'
  ///
  /// In en, this message translates to:
  /// **'{count} complex'**
  String polynomialComplexCount(int count);

  /// Label of the field of the coefficient without x
  ///
  /// In en, this message translates to:
  /// **'Constant'**
  String get polynomialConstantLabel;

  /// Option for equations of degree 3
  ///
  /// In en, this message translates to:
  /// **'Cubic'**
  String get polynomialCubic;

  /// Name of the options for the degree of the equation
  ///
  /// In en, this message translates to:
  /// **'Degree'**
  String get polynomialDegreeLabel;

  /// Label of the derivative of the polynomial
  ///
  /// In en, this message translates to:
  /// **'Derivative'**
  String get polynomialDerivativeLabel;

  /// Description of the polynomials tool on its home card
  ///
  /// In en, this message translates to:
  /// **'Roots up to degree 8, real or complex coefficients.'**
  String get polynomialDescription;

  /// Description of the polynomials tool on its home card, on phones
  ///
  /// In en, this message translates to:
  /// **'Up to degree 8'**
  String get polynomialDescriptionShort;

  /// Label of the discriminant of the polynomial
  ///
  /// In en, this message translates to:
  /// **'Discriminant'**
  String get polynomialDiscriminantLabel;

  /// Shown in place of the results before the first calculation
  ///
  /// In en, this message translates to:
  /// **'Enter the coefficients and solve'**
  String get polynomialEmptyMessage;

  /// Label of the polynomial written as a product
  ///
  /// In en, this message translates to:
  /// **'Factored form'**
  String get polynomialFactorsLabel;

  /// Below polynomialFailedTitle
  ///
  /// In en, this message translates to:
  /// **'The coefficients are too large or too small to get accurate roots.'**
  String get polynomialFailedMessage;

  /// Shown when the roots can't be calculated
  ///
  /// In en, this message translates to:
  /// **'This equation can\'t be solved'**
  String get polynomialFailedTitle;

  /// What screen readers announce for the graph of the polynomials page
  ///
  /// In en, this message translates to:
  /// **'Graph of {equation}'**
  String polynomialGraphLabel(String equation);

  /// Shown in place of the graph
  ///
  /// In en, this message translates to:
  /// **'There is no graph for this equation: it needs real coefficients that are not too large.'**
  String get polynomialGraphMissing;

  /// Below the fields of the coefficients
  ///
  /// In en, this message translates to:
  /// **'You can also type complex values, such as 3+2i.'**
  String get polynomialInputHint;

  /// Error of a single coefficient, only for screen readers
  ///
  /// In en, this message translates to:
  /// **'Not a valid value'**
  String get polynomialInvalidCoefficient;

  /// What the fields accept, below polynomialInvalidTitle
  ///
  /// In en, this message translates to:
  /// **'Use values such as -2, 1/3 or 3+2i. The first one can\'t be 0.'**
  String get polynomialInvalidMessage;

  /// Shown when some coefficients can't be used
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted coefficients'**
  String get polynomialInvalidTitle;

  /// Option for equations of degree 1
  ///
  /// In en, this message translates to:
  /// **'Linear'**
  String get polynomialLinear;

  /// Button that lowers the degree by one
  ///
  /// In en, this message translates to:
  /// **'Lower the degree'**
  String get polynomialLowerDegreeAction;

  /// Shown as the discriminant of linear equations
  ///
  /// In en, this message translates to:
  /// **'Not defined'**
  String get polynomialNotDefined;

  /// Option for equations of degree 2
  ///
  /// In en, this message translates to:
  /// **'Quadratic'**
  String get polynomialQuadratic;

  /// Option for equations of degree 4
  ///
  /// In en, this message translates to:
  /// **'Quartic'**
  String get polynomialQuartic;

  /// Button that raises the degree by one
  ///
  /// In en, this message translates to:
  /// **'Raise the degree'**
  String get polynomialRaiseDegreeAction;

  /// How many roots are real, such as '3 real'
  ///
  /// In en, this message translates to:
  /// **'{count} real'**
  String polynomialRealCount(int count);

  /// Label of how many roots there are
  ///
  /// In en, this message translates to:
  /// **'Roots'**
  String get polynomialRootsLabel;

  /// Button that solves the equation
  ///
  /// In en, this message translates to:
  /// **'Solve'**
  String get polynomialSubmitAction;

  /// Title of the polynomials page
  ///
  /// In en, this message translates to:
  /// **'Polynomial equations'**
  String get polynomialTitle;

  /// Tab of the nonlinear equations tool on phones
  ///
  /// In en, this message translates to:
  /// **'Nonlinear'**
  String get solverTabNonlinear;

  /// Tab of the polynomials tool on phones
  ///
  /// In en, this message translates to:
  /// **'Polynomial'**
  String get solverTabPolynomial;

  /// Tab of the systems of equations tool on phones
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get solverTabSystem;

  /// Title of the calculations of each unknown, from the last to the first, after the Gauss method
  ///
  /// In en, this message translates to:
  /// **'Back substitution'**
  String get systemBackSubstitutionTitle;

  /// Header of the column with the largest change of the values in each step of an iterative method
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get systemChangeHeader;

  /// Title of the card with the matrices of the Cholesky method
  ///
  /// In en, this message translates to:
  /// **'Cholesky factors'**
  String get systemCholeskyFactorsTitle;

  /// Description of the systems of equations tool on its home card
  ///
  /// In en, this message translates to:
  /// **'Gauss, LU, Cholesky, Jacobi, Gauss–Seidel, SOR.'**
  String get systemDescription;

  /// Description of the systems of equations tool on its home card, on phones
  ///
  /// In en, this message translates to:
  /// **'Direct, iterative'**
  String get systemDescriptionShort;

  /// Label of the group of methods that calculate the solution directly
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get systemDirectLabel;

  /// Name of the property of a matrix whose diagonal has the largest values
  ///
  /// In en, this message translates to:
  /// **'Diagonally dominant'**
  String get systemDominantLabel;

  /// Title of the card with the matrix calculated by the Gauss method
  ///
  /// In en, this message translates to:
  /// **'After elimination'**
  String get systemEliminationTitle;

  /// Shown in place of the solution before the first calculation
  ///
  /// In en, this message translates to:
  /// **'Solve the system to see its solution'**
  String get systemEmptyMessage;

  /// Title of the card with the coefficients and the known values of the system
  ///
  /// In en, this message translates to:
  /// **'Augmented matrix [A | b]'**
  String get systemFormTitle;

  /// Description of the graph of a system with two unknowns, for screen readers
  ///
  /// In en, this message translates to:
  /// **'Graph of {first} and {second}, which cross at the solution'**
  String systemGraphLabel(String first, String second);

  /// Error below the field of the maximum number of steps
  ///
  /// In en, this message translates to:
  /// **'From 1 to {max}'**
  String systemInvalidMaxSteps(int max);

  /// Error below the field of the relaxation, which can't be 0 or 2
  ///
  /// In en, this message translates to:
  /// **'Between 0 and 2'**
  String get systemInvalidRelaxation;

  /// Error below the field of the tolerance
  ///
  /// In en, this message translates to:
  /// **'Not a positive number'**
  String get systemInvalidTolerance;

  /// Label of the group of methods that improve the solution step by step
  ///
  /// In en, this message translates to:
  /// **'Iterative'**
  String get systemIterativeLabel;

  /// Name of a cell of the known values of the system, read by screen readers and shown while editing it on phones
  ///
  /// In en, this message translates to:
  /// **'Known value {row}'**
  String systemKnownValueLabel(int row);

  /// Title of the card with the matrices of the LU method
  ///
  /// In en, this message translates to:
  /// **'LU factors'**
  String get systemLuFactorsTitle;

  /// Explains why the system has infinitely many solutions
  ///
  /// In en, this message translates to:
  /// **'Some of the equations follow from the others, so they are not enough to find every unknown.'**
  String get systemManySolutionsMessage;

  /// Headline shown when the system has infinitely many solutions
  ///
  /// In en, this message translates to:
  /// **'Infinitely many solutions'**
  String get systemManySolutionsTitle;

  /// Label of the field of the maximum number of steps
  ///
  /// In en, this message translates to:
  /// **'Max steps'**
  String get systemMaxStepsLabel;

  /// Title of the card where the user chooses the method
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get systemMethodTitle;

  /// Explains why the system has no solution
  ///
  /// In en, this message translates to:
  /// **'The equations contradict each other, so no values can satisfy all of them.'**
  String get systemNoSolutionMessage;

  /// Headline shown when the system has no solution
  ///
  /// In en, this message translates to:
  /// **'No solution'**
  String get systemNoSolutionTitle;

  /// Explains why an iterative method failed
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The values still change after 1 step. Try a direct method.} other{The values still change after {count} steps. Try a direct method.}}'**
  String systemNotConvergedMessage(int count);

  /// Headline shown when an iterative method used all of its steps
  ///
  /// In en, this message translates to:
  /// **'{method} does not converge'**
  String systemNotConvergedTitle(String method);

  /// Number of solutions of a system that was solved
  ///
  /// In en, this message translates to:
  /// **'Exactly one'**
  String get systemOneSolution;

  /// Label of the field of the relaxation of the SOR method
  ///
  /// In en, this message translates to:
  /// **'Relaxation ω'**
  String get systemRelaxationLabel;

  /// Name of the distance between the two sides of the equations
  ///
  /// In en, this message translates to:
  /// **'Residual ‖Ax − b‖'**
  String get systemResidualLabel;

  /// The formula of a decomposition that changes the order of the rows, such as 2, 1, 3
  ///
  /// In en, this message translates to:
  /// **'{formula}, with rows in the order {order}'**
  String systemRowOrder(String formula, String order);

  /// Title of the card with the unknowns and the properties of the system
  ///
  /// In en, this message translates to:
  /// **'Solution'**
  String get systemSolutionTitle;

  /// Label of the number of solutions
  ///
  /// In en, this message translates to:
  /// **'Solutions'**
  String get systemSolutionsLabel;

  /// Name of the field of the starting value of an unknown, for screen readers
  ///
  /// In en, this message translates to:
  /// **'Starting value of {name}'**
  String systemStartLabel(String name);

  /// Label of the fields of the starting values of an iterative method
  ///
  /// In en, this message translates to:
  /// **'Starting values'**
  String get systemStartsLabel;

  /// Label of the number of steps made by an iterative method, and title of the card that lists them
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get systemStepsLabel;

  /// Explains when an iterative method stops
  ///
  /// In en, this message translates to:
  /// **'It stops when no value changes by more than the tolerance.'**
  String get systemStepsNote;

  /// Button that solves the system
  ///
  /// In en, this message translates to:
  /// **'Solve'**
  String get systemSubmitAction;

  /// Title of the systems of equations page
  ///
  /// In en, this message translates to:
  /// **'Systems of equations'**
  String get systemTitle;

  /// Label of the field of the tolerance
  ///
  /// In en, this message translates to:
  /// **'Tolerance'**
  String get systemToleranceLabel;

  /// Headline shown when a method can't solve the system
  ///
  /// In en, this message translates to:
  /// **'{method} unavailable'**
  String systemUnavailableTitle(String method);

  /// Shown in place of the steps of a method before the first calculation
  ///
  /// In en, this message translates to:
  /// **'How the method gets there'**
  String get systemWorkEmptyMessage;

  /// Explains why an iterative method can't solve a system with a zero on the diagonal
  ///
  /// In en, this message translates to:
  /// **'It divides by the values on the diagonal of A, and one of them is zero. Reorder the equations, or choose a direct method.'**
  String get systemZeroOnDiagonalMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
