// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Solvo';

  @override
  String get comingSoonMessage => 'Stiamo ancora lavorando a questo strumento.';

  @override
  String get comingSoonTitle => 'In arrivo';

  @override
  String get darkMode => 'Modalità scura';

  @override
  String get destinationHome => 'Home';

  @override
  String get destinationIntegral => 'Integrali';

  @override
  String get destinationIntegralShort => 'Integrali';

  @override
  String get destinationMatrix => 'Matrici';

  @override
  String get destinationMatrixShort => 'Matrici';

  @override
  String get destinationNonlinear => 'Non lineari';

  @override
  String get destinationNonlinearShort => 'Radici';

  @override
  String get destinationPlot => 'Grafico di funzioni';

  @override
  String get destinationPlotShort => 'Grafico';

  @override
  String get destinationPolynomial => 'Polinomi';

  @override
  String get destinationPolynomialShort => 'Polinomi';

  @override
  String get destinationSystem => 'Sistemi lineari';

  @override
  String get destinationSystemShort => 'Sistemi';

  @override
  String get errorPageAction => 'Vai alla Home';

  @override
  String get errorPageMessage =>
      'Il link potrebbe essere errato o la pagina potrebbe essere stata spostata.';

  @override
  String get errorPageTitle => 'Pagina non trovata';

  @override
  String get graphResetAction => 'Ripristina vista';

  @override
  String get graphZoomInAction => 'Ingrandisci';

  @override
  String get graphZoomOutAction => 'Riduci';

  @override
  String get groupExplore => 'Esplora';

  @override
  String get groupOverview => 'Panoramica';

  @override
  String get groupSolve => 'Risolvi';

  @override
  String get homeHistoryEmpty => 'Qui appariranno i tuoi calcoli più recenti.';

  @override
  String get homeHistoryTitle => 'Cronologia';

  @override
  String get homeToolsTitle => 'Strumenti';

  @override
  String get integralAdaptiveRule => 'Adattiva';

  @override
  String get integralDescription =>
      'Regole di Simpson, del punto medio, del trapezio e adattiva.';

  @override
  String get integralDescriptionShort => '4 regole di quadratura';

  @override
  String get integralEmptyMessage => 'Scrivi una funzione e i suoi estremi';

  @override
  String get integralFunctionHint => 'x * sin(x)';

  @override
  String get integralFunctionLabel => 'Integranda';

  @override
  String integralGapHeader(String rule) {
    return 'Scarto da $rule';
  }

  @override
  String integralGraphLabel(String function) {
    return 'Grafico di $function con l\'area dell\'integrale';
  }

  @override
  String get integralInaccurateMessage =>
      'La funzione potrebbe non essere definita tra gli estremi, o variare troppo rapidamente.';

  @override
  String get integralInaccurateTitle =>
      'Questi risultati potrebbero essere errati';

  @override
  String get integralIntervalsLabel => 'Intervalli n';

  @override
  String get integralInvalidBound => 'Non è un numero';

  @override
  String get integralInvalidFunction => 'Non è una funzione valida di x';

  @override
  String get integralLowerBoundLabel => 'Estremo inferiore a';

  @override
  String get integralMidpointRule => 'Punto medio';

  @override
  String get integralResultHeader => 'Risultato';

  @override
  String integralResultLabel(String function, String lower, String upper) {
    return '∫ $function dx da $lower a $upper';
  }

  @override
  String get integralRuleTitle => 'Regola';

  @override
  String integralSelectedRule(String rule) {
    return '$rule (selezionata)';
  }

  @override
  String get integralSimpsonRule => 'Simpson';

  @override
  String get integralSubmitAction => 'Integra';

  @override
  String get integralTitle => 'Integrale definito';

  @override
  String get integralTrapezoidRule => 'Trapezi';

  @override
  String get integralUpperBoundLabel => 'Estremo superiore b';

  @override
  String get matrixDescription =>
      'Rango, determinante, autovalori, LU, QR, SVD.';

  @override
  String get matrixDescriptionShort => 'Autovalori, SVD, LU';

  @override
  String get matrixTitle => 'Analisi di matrici';

  @override
  String get nonlinearDescription =>
      'Newton, Brent, bisezione, secante e altri quattro.';

  @override
  String get nonlinearDescriptionShort => '8 metodi';

  @override
  String get nonlinearTitle => 'Equazioni non lineari';

  @override
  String get plotAddAction => 'Aggiungi funzione';

  @override
  String get plotAddActionShort => 'Aggiungi';

  @override
  String get plotDescription =>
      'Disegna, esplora e confronta quante curve vuoi.';

  @override
  String get plotDescriptionShort => 'Esplora le curve';

  @override
  String get plotEmptyMessage =>
      'Aggiungi una funzione per vederne il grafico.';

  @override
  String plotFunctionLabel(int number) {
    return 'Funzione $number';
  }

  @override
  String get plotFunctionsTitle => 'Funzioni';

  @override
  String plotGraphLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Grafico di $count funzioni',
      one: 'Grafico di 1 funzione',
      zero: 'Grafico vuoto',
    );
    return '$_temp0';
  }

  @override
  String plotHideAction(int number) {
    return 'Nascondi funzione $number';
  }

  @override
  String get plotInvalidFunction => 'Non è una funzione valida di x';

  @override
  String get plotNewFunctionHint => 'scrivi una funzione';

  @override
  String get plotNewFunctionLabel => 'Nuova funzione';

  @override
  String plotRemoveAction(int number) {
    return 'Rimuovi funzione $number';
  }

  @override
  String plotShowAction(int number) {
    return 'Mostra funzione $number';
  }

  @override
  String get plotTitle => 'Grafico di funzioni';

  @override
  String get polynomialDescription =>
      'Radici di qualsiasi grado, con coefficienti reali o complessi.';

  @override
  String get polynomialDescriptionShort => 'Qualsiasi grado';

  @override
  String get polynomialTitle => 'Equazioni polinomiali';

  @override
  String get solverTabNonlinear => 'Non lineari';

  @override
  String get solverTabPolynomial => 'Polinomi';

  @override
  String get solverTabSystem => 'Sistemi';

  @override
  String get systemDescription =>
      'Gauss, LU, Cholesky, Jacobi, Gauss–Seidel, SOR.';

  @override
  String get systemDescriptionShort => 'Diretti, iterativi';

  @override
  String get systemTitle => 'Sistemi di equazioni';
}
