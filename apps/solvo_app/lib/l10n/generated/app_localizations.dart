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

  /// The name of the app
  ///
  /// In en, this message translates to:
  /// **'Solvo'**
  String get appName;

  /// Shown on the page of a tool that is not available yet
  ///
  /// In en, this message translates to:
  /// **'We\'re still working on this tool.'**
  String get comingSoonMessage;

  /// Title shown on the page of a tool that is not available yet
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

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

  /// Shown on the home page in place of the history when there are no calculations yet
  ///
  /// In en, this message translates to:
  /// **'Your latest calculations will appear here.'**
  String get homeHistoryEmpty;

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

  /// Explains why the results of an integral may be wrong
  ///
  /// In en, this message translates to:
  /// **'The function may be undefined between the bounds, or change too quickly.'**
  String get integralInaccurateMessage;

  /// Title of the warning shown when the results of an integral may be wrong
  ///
  /// In en, this message translates to:
  /// **'These results may be wrong'**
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

  /// Title of the matrices page
  ///
  /// In en, this message translates to:
  /// **'Matrix analysis'**
  String get matrixTitle;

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

  /// Title of the nonlinear equations page
  ///
  /// In en, this message translates to:
  /// **'Nonlinear equations'**
  String get nonlinearTitle;

  /// Button that adds the typed function to the plot
  ///
  /// In en, this message translates to:
  /// **'Add function'**
  String get plotAddAction;

  /// Button that adds an empty function to the plot, on phones
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get plotAddActionShort;

  /// Description of the function plot tool on its home card
  ///
  /// In en, this message translates to:
  /// **'Plot, trace and compare any number of curves.'**
  String get plotDescription;

  /// Description of the function plot tool on its home card, on phones
  ///
  /// In en, this message translates to:
  /// **'Trace curves'**
  String get plotDescriptionShort;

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

  /// Description of the polynomials tool on its home card
  ///
  /// In en, this message translates to:
  /// **'Roots of any degree, real or complex coefficients.'**
  String get polynomialDescription;

  /// Description of the polynomials tool on its home card, on phones
  ///
  /// In en, this message translates to:
  /// **'Any degree'**
  String get polynomialDescriptionShort;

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

  /// Title of the systems of equations page
  ///
  /// In en, this message translates to:
  /// **'Systems of equations'**
  String get systemTitle;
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
