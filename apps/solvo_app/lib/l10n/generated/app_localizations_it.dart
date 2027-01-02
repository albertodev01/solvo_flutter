// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get ambiguousCommaError => 'Togli la virgola o usa il punto';

  @override
  String get ambiguousCommaMessage =>
      'Nei numeri come 1,000 la virgola è ambigua: toglila o usa il punto.';

  @override
  String get appName => 'Solvo';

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
  String get homeHistoryClearAction => 'Cancella cronologia';

  @override
  String get homeHistoryClearCancel => 'Annulla';

  @override
  String get homeHistoryClearConfirm => 'Cancella';

  @override
  String get homeHistoryClearMessage =>
      'I tuoi calcoli più recenti saranno eliminati da questo dispositivo. Non potrai recuperarli.';

  @override
  String get homeHistoryClearTitle => 'Cancellare la cronologia?';

  @override
  String get homeHistoryEmpty => 'Qui appariranno i tuoi calcoli più recenti.';

  @override
  String homeHistoryOpenAction(String tool) {
    return 'Apri in $tool';
  }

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
  String get integralInaccurateRuleMessage =>
      'Questa regola non è abbastanza precisa qui. Prova con più intervalli o con la regola adattiva.';

  @override
  String get integralInaccurateTitle =>
      'Questo risultato potrebbe essere errato';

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
  String matrixCellLabel(int row, int column) {
    return 'Riga $row, colonna $column';
  }

  @override
  String get matrixCharacteristicPolynomial => 'Polinomio caratteristico';

  @override
  String matrixCholeskyDescription(String transpose) {
    return 'A = L · L$transpose, dove L è triangolare inferiore.';
  }

  @override
  String get matrixCholeskyMissingTitle => 'Cholesky non disponibile';

  @override
  String get matrixCholeskyNotHermitian =>
      'Richiede una matrice A hermitiana e definita positiva. Questa A non è hermitiana.';

  @override
  String get matrixCholeskyNotPositive =>
      'Richiede una matrice A simmetrica e definita positiva. Questa A non è definita positiva.';

  @override
  String get matrixCholeskyNotPositiveComplex =>
      'Richiede una matrice A hermitiana e definita positiva. Questa A non è definita positiva.';

  @override
  String get matrixCholeskyNotSymmetric =>
      'Richiede una matrice A simmetrica e definita positiva. Questa A non è simmetrica.';

  @override
  String get matrixDecompositionsTitle => 'Decomposizioni';

  @override
  String get matrixDescription =>
      'Rango, determinante, autovalori, LU, QR, SVD.';

  @override
  String get matrixDescriptionShort => 'Autovalori, SVD, LU';

  @override
  String get matrixDeterminant => 'Determinante';

  @override
  String get matrixDiagonal => 'Diagonale';

  @override
  String get matrixDoneAction => 'Fine';

  @override
  String get matrixEigenDecomposition => 'Autovalori';

  @override
  String get matrixEigenDescription =>
      'A = V · D · V⁻¹, dove D contiene gli autovalori e le colonne di V sono gli autovettori.';

  @override
  String get matrixEigenMissing =>
      'Questa matrice non è diagonalizzabile, perché non ha abbastanza autovettori indipendenti.';

  @override
  String get matrixEigenvaluesTitle => 'Autovalori';

  @override
  String get matrixEmptyMessage => 'Compila la matrice e analizzala';

  @override
  String matrixFactorLabel(String name) {
    return 'Matrice $name';
  }

  @override
  String get matrixFormTitle => 'Matrice A';

  @override
  String get matrixHermitian => 'Hermitiana';

  @override
  String get matrixInputHint =>
      'Puoi scrivere anche valori complessi, come 3+2i.';

  @override
  String get matrixInvalidCell => 'Non è un valore valido';

  @override
  String get matrixInvalidMessage => 'Usa valori come -2, 1/3 o 3+2i.';

  @override
  String get matrixInvalidTitle => 'Controlla le celle evidenziate';

  @override
  String get matrixInverseMissing =>
      'A non ha un\'inversa, perché il suo determinante è zero.';

  @override
  String get matrixInvertible => 'Invertibile';

  @override
  String get matrixLuDescription =>
      'P · A = L · U, dove P riordina le righe, L è triangolare inferiore e U è triangolare superiore.';

  @override
  String get matrixNextCellAction => 'Cella successiva';

  @override
  String get matrixNo => 'No';

  @override
  String get matrixPreviousCellAction => 'Cella precedente';

  @override
  String get matrixPropertiesTitle => 'Proprietà';

  @override
  String get matrixQrDescription =>
      'A = Q · R, dove le colonne di Q sono ortonormali e R è triangolare superiore.';

  @override
  String get matrixRank => 'Rango';

  @override
  String get matrixRelatedTitle => 'Trasposta e inversa';

  @override
  String get matrixSizeLabel => 'Dimensione';

  @override
  String get matrixSubmitAction => 'Analizza';

  @override
  String matrixSvdDescription(String transpose) {
    return 'A = U · Σ · V$transpose, dove i valori singolari sono sulla diagonale di Σ.';
  }

  @override
  String get matrixSymmetric => 'Simmetrica';

  @override
  String get matrixTapHint =>
      'Tocca un valore per modificarlo. Vanno bene anche quelli complessi, come 3+2i.';

  @override
  String get matrixTitle => 'Analisi di matrici';

  @override
  String get matrixTrace => 'Traccia';

  @override
  String get matrixYes => 'Sì';

  @override
  String get nonlinearBisectionMethod => 'Bisezione';

  @override
  String get nonlinearBrentMethod => 'Brent';

  @override
  String get nonlinearChordsMethod => 'Corde';

  @override
  String get nonlinearConvergenceLabel => 'Convergenza';

  @override
  String get nonlinearDescription =>
      'Newton, Brent, bisezione, secante e altri quattro.';

  @override
  String get nonlinearDescriptionShort => '8 metodi';

  @override
  String get nonlinearEfficiencyLabel => 'Efficienza';

  @override
  String get nonlinearEmptyMessage => 'Scrivi un\'equazione e da dove partire';

  @override
  String get nonlinearEquationLabel => 'Equazione';

  @override
  String nonlinearGraphLabel(String function) {
    return 'Grafico di $function con i passi del metodo';
  }

  @override
  String nonlinearGraphRoot(String value) {
    return 'radice ≈ $value';
  }

  @override
  String get nonlinearGuessesTitle => 'Approssimazioni';

  @override
  String get nonlinearIntervalHint =>
      'Richiede un intervallo in cui f(a) e f(b) hanno segni opposti.';

  @override
  String get nonlinearInvalidFunction => 'Non è una funzione valida di x';

  @override
  String nonlinearInvalidMaxSteps(int max) {
    return 'Da 1 a $max';
  }

  @override
  String get nonlinearInvalidNumber => 'Non è un numero';

  @override
  String get nonlinearInvalidTolerance => 'Non è un numero positivo';

  @override
  String get nonlinearLowerBoundLabel => 'Estremo inferiore a';

  @override
  String get nonlinearMaxStepsLabel => 'Passi max';

  @override
  String get nonlinearMethodTitle => 'Metodo';

  @override
  String get nonlinearNewtonMethod => 'Newton';

  @override
  String get nonlinearNoRootTitle => 'Nessuna radice trovata';

  @override
  String get nonlinearNotZeroMessage =>
      'Il metodo è arrivato dove la funzione ha un salto o tende all\'infinito, non dove è zero.';

  @override
  String get nonlinearOutOfStepsMessage =>
      'Il metodo ha usato tutti i passi. Aumentali, oppure parti più vicino alla radice.';

  @override
  String get nonlinearPointHint => 'Parte da un punto vicino alla radice.';

  @override
  String get nonlinearRegulaFalsiMethod => 'Regula falsi';

  @override
  String get nonlinearRiddersMethod => 'Ridders';

  @override
  String get nonlinearRootLabel => 'Radice';

  @override
  String get nonlinearSameSignMessage =>
      'f(a) e f(b) hanno lo stesso segno. Scegli un intervallo in cui hanno segni opposti.';

  @override
  String get nonlinearSameSignTitle =>
      'Questo intervallo potrebbe non contenere radici';

  @override
  String get nonlinearSecantMethod => 'Secante';

  @override
  String nonlinearStartLabel(String name) {
    return 'Inizio $name';
  }

  @override
  String get nonlinearSteffensenMethod => 'Steffensen';

  @override
  String get nonlinearStepsLabel => 'Passi';

  @override
  String get nonlinearStoppedMessage =>
      'È arrivato in un punto in cui la funzione non è definita o è piatta. Prova a partire da un altro punto.';

  @override
  String get nonlinearStoppedTitle => 'Il metodo si è dovuto fermare';

  @override
  String get nonlinearSubmitAction => 'Trova la radice';

  @override
  String get nonlinearTitle => 'Equazioni non lineari';

  @override
  String get nonlinearToleranceLabel => 'Tolleranza';

  @override
  String get nonlinearTwoPointsHint => 'Parte da due punti vicini alla radice.';

  @override
  String get nonlinearUpperBoundLabel => 'Estremo superiore b';

  @override
  String get plotAddAction => 'Aggiungi funzione';

  @override
  String get plotAddActionShort => 'Aggiungi';

  @override
  String get plotDescription => 'Disegna, esplora e confronta più curve.';

  @override
  String get plotDescriptionShort => 'Esplora le curve';

  @override
  String get plotDoneAction => 'Fatto';

  @override
  String get plotEmptyMessage =>
      'Aggiungi una funzione per vederne il grafico.';

  @override
  String plotFunctionLabel(int number) {
    return 'Funzione $number';
  }

  @override
  String plotFunctionsAction(int count) {
    return 'Funzioni ($count)';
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
  String plotLimitMessage(int count) {
    return 'Puoi disegnare fino a $count funzioni.';
  }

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
  String get polynomialAnyDegree => 'Altro';

  @override
  String get polynomialClearAction => 'Svuota';

  @override
  String polynomialComplexCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count complesse',
      one: '1 complessa',
    );
    return '$_temp0';
  }

  @override
  String get polynomialConstantLabel => 'Costante';

  @override
  String get polynomialCubic => 'Cubica';

  @override
  String get polynomialDegreeLabel => 'Grado';

  @override
  String get polynomialDerivativeLabel => 'Derivata';

  @override
  String get polynomialDescription =>
      'Radici di qualsiasi grado, con coefficienti reali o complessi.';

  @override
  String get polynomialDescriptionShort => 'Qualsiasi grado';

  @override
  String get polynomialDiscriminantLabel => 'Discriminante';

  @override
  String get polynomialEmptyMessage => 'Scrivi i coefficienti e risolvi';

  @override
  String get polynomialFactorsLabel => 'Fattorizzazione';

  @override
  String get polynomialFailedMessage =>
      'I coefficienti sono troppo grandi o troppo piccoli per ottenere radici accurate.';

  @override
  String get polynomialFailedTitle => 'Impossibile risolvere questa equazione';

  @override
  String polynomialGraphLabel(String equation) {
    return 'Grafico di $equation';
  }

  @override
  String get polynomialGraphMissing =>
      'Il grafico di questa equazione non è disponibile: servono coefficienti reali e non troppo grandi.';

  @override
  String get polynomialInputHint =>
      'Puoi scrivere anche valori complessi, come 3+2i.';

  @override
  String get polynomialInvalidCoefficient => 'Non è un valore valido';

  @override
  String get polynomialInvalidMessage =>
      'Usa valori come -2, 1/3 o 3+2i. Il primo non può essere 0.';

  @override
  String get polynomialInvalidTitle => 'Controlla i coefficienti evidenziati';

  @override
  String get polynomialLinear => 'Lineare';

  @override
  String get polynomialLowerDegreeAction => 'Riduci il grado';

  @override
  String get polynomialNotDefined => 'Non definito';

  @override
  String get polynomialQuadratic => 'Quadratica';

  @override
  String get polynomialQuartic => 'Quartica';

  @override
  String get polynomialRaiseDegreeAction => 'Aumenta il grado';

  @override
  String polynomialRealCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reali',
      one: '1 reale',
    );
    return '$_temp0';
  }

  @override
  String get polynomialRootsLabel => 'Radici';

  @override
  String get polynomialSubmitAction => 'Risolvi';

  @override
  String get polynomialTitle => 'Equazioni polinomiali';

  @override
  String get solverTabNonlinear => 'Non lineari';

  @override
  String get solverTabPolynomial => 'Polinomi';

  @override
  String get solverTabSystem => 'Sistemi';

  @override
  String get systemBackSubstitutionTitle => 'Sostituzione all\'indietro';

  @override
  String get systemChangeHeader => 'Variazione';

  @override
  String get systemCholeskyFactorsTitle => 'Fattori di Cholesky';

  @override
  String get systemDescription =>
      'Gauss, LU, Cholesky, Jacobi, Gauss–Seidel, SOR.';

  @override
  String get systemDescriptionShort => 'Diretti, iterativi';

  @override
  String get systemDirectLabel => 'Diretti';

  @override
  String get systemDominantLabel => 'Diagonale dominante';

  @override
  String get systemEliminationTitle => 'Dopo l\'eliminazione';

  @override
  String get systemEmptyMessage =>
      'Risolvi il sistema per vederne la soluzione';

  @override
  String get systemFormTitle => 'Matrice completa [A | b]';

  @override
  String systemGraphLabel(String first, String second) {
    return 'Grafico di $first e $second, che si incrociano nella soluzione';
  }

  @override
  String systemInvalidMaxSteps(int max) {
    return 'Da 1 a $max';
  }

  @override
  String get systemInvalidRelaxation => 'Tra 0 e 2';

  @override
  String get systemInvalidTolerance => 'Non è un numero positivo';

  @override
  String get systemIterativeLabel => 'Iterativi';

  @override
  String systemKnownValueLabel(int row) {
    return 'Termine noto $row';
  }

  @override
  String get systemLuFactorsTitle => 'Fattori LU';

  @override
  String get systemManySolutionsMessage =>
      'Alcune equazioni dipendono dalle altre, quindi non bastano per trovare tutte le incognite.';

  @override
  String get systemManySolutionsTitle => 'Infinite soluzioni';

  @override
  String get systemMaxStepsLabel => 'Passi max';

  @override
  String get systemMethodTitle => 'Metodo';

  @override
  String get systemNoSolutionMessage =>
      'Le equazioni si contraddicono, quindi nessun valore può soddisfarle tutte.';

  @override
  String get systemNoSolutionTitle => 'Nessuna soluzione';

  @override
  String systemNotConvergedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'I valori cambiano ancora dopo $count passi. Prova un metodo diretto.',
      one: 'I valori cambiano ancora dopo 1 passo. Prova un metodo diretto.',
    );
    return '$_temp0';
  }

  @override
  String systemNotConvergedTitle(String method) {
    return '$method non converge';
  }

  @override
  String get systemOneSolution => 'Una sola';

  @override
  String get systemRelaxationLabel => 'Rilassamento ω';

  @override
  String get systemResidualLabel => 'Residuo ‖Ax − b‖';

  @override
  String systemRowOrder(String formula, String order) {
    return '$formula, con le righe nell\'ordine $order';
  }

  @override
  String get systemSolutionTitle => 'Soluzione';

  @override
  String get systemSolutionsLabel => 'Soluzioni';

  @override
  String systemStartLabel(String name) {
    return 'Valore iniziale di $name';
  }

  @override
  String get systemStartsLabel => 'Valori iniziali';

  @override
  String get systemStepsLabel => 'Passi';

  @override
  String get systemStepsNote =>
      'Si ferma quando nessun valore cambia più della tolleranza.';

  @override
  String get systemSubmitAction => 'Risolvi';

  @override
  String get systemTitle => 'Sistemi di equazioni';

  @override
  String get systemToleranceLabel => 'Tolleranza';

  @override
  String systemUnavailableTitle(String method) {
    return '$method non disponibile';
  }

  @override
  String get systemWorkEmptyMessage => 'Come ci arriva il metodo';

  @override
  String get systemZeroOnDiagonalMessage =>
      'Divide per i valori sulla diagonale di A, e uno di questi è zero. Riordina le equazioni, oppure scegli un metodo diretto.';
}
