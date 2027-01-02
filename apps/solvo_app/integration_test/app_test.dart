import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:solvo_app/core/theme/theme.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_app/main.dart' as app;
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_ui/solvo_ui.dart';

import 'utils/tester_extension.dart';

/// What to type in a tool, and the result that the home page then shows.
typedef _Calculation = ({
  int card,
  List<String> texts,
  String Function(AppLocalizations l10n) action,
  String result,
});

// Keep every test in this file: Flutter builds the application again for each
// file.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// The position of the function plot among the cards of the home page.
  const plotCard = 3;

  /// One for each tool, except for the function plot, which has no result.
  final calculations = <_Calculation>[
    (
      card: 0,
      texts: ['1', '-5', '6'],
      action: (l10n) => l10n.polynomialSubmitAction,
      result: '2, 3',
    ),
    (
      card: 1,
      texts: ['cos(x) - x', '1'],
      action: (l10n) => l10n.nonlinearSubmitAction,
      result: 'x ≈ 0.7390851332',
    ),
    (
      card: 2,
      texts: ['2', '1', '5', '1', '-1', '1'],
      action: (l10n) => l10n.systemSubmitAction,
      result: 'x = (2, 1)',
    ),
    (
      card: 4,
      texts: ['4', '1', '1', '3'],
      action: (l10n) => l10n.matrixSubmitAction,
      result: 'det = 11',
    ),
    (
      card: 5,
      texts: ['x^2', '0', '3'],
      action: (l10n) => l10n.integralSubmitAction,
      result: '≈ 9',
    ),
  ];

  late Directory folder;

  setUp(() async {
    // On macOS, the folder may not exist yet.
    final parent = await getTemporaryDirectory();
    await parent.create(recursive: true);
    folder = await parent.createTemp('solvo_test');
  });

  tearDown(() => folder.delete(recursive: true));

  Future<void> solve(WidgetTester tester, _Calculation calculation) async {
    final (:card, :texts, :action, result: _) = calculation;

    await tester.openTool(card);
    await tester.submit(texts, label: action(tester.l10n));
    await tester.goHome();
  }

  ThemeMode? themeOf(WidgetTester tester) {
    return tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;
  }

  group('Solvo', () {
    // It opens the data of the application on this device, unlike the other
    // tests, so it must not calculate anything.
    testWidgets('starts from its entry point', (tester) async {
      await app.main();
      await tester.pumpAndSettle();

      expect(find.byType(HomeView), findsOneWidget);
      expect(HydratedBloc.storage, isA<HydratedStorage>());

      await tester.closeApp();
    });

    // The fonts are the real ones only here. A text that doesn't fit throws an
    // error, which makes the test fail.
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('solves with every tool in "$locale"', (tester) async {
        tester.platformDispatcher.localesTestValue = [locale];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);

        await tester.startApp(folder);
        expect(tester.l10n.localeName, locale.languageCode);

        for (final calculation in calculations) {
          await solve(tester, calculation);
          expect(find.text(calculation.result), findsOneWidget);
        }

        await tester.openTool(plotCard);
        await tester.scrollAndTap(
          find.widgetWithText(SolvoButton, tester.l10n.plotAddAction),
        );
        await tester.submit(['sin(x)'], label: tester.l10n.plotDoneAction);

        expect(find.byType(FunctionsPanel), findsNothing);
        final graph = tester.widget<EquationsGraph>(
          find.byType(EquationsGraph),
        );

        expect(graph.functions, hasLength(1));
        await tester.goHome();

        // The last calculation is the first one of the history.
        await tester.scrollAndTap(
          find.byTooltip(
            tester.l10n.homeHistoryOpenAction(tester.l10n.destinationIntegral),
          ),
        );
        expect(
          find.descendant(
            of: find.byType(IntegralResult),
            matching: find.text(calculations.last.result),
          ),
          findsOneWidget,
        );

        await tester.closeApp();
      });
    }

    testWidgets('keeps the history and the theme after a restart', (
      tester,
    ) async {
      final calculation = calculations.first;

      await tester.startApp(folder);
      expect(find.text(tester.l10n.homeHistoryEmpty), findsOneWidget);

      await tester.scrollAndTap(find.byType(ThemeModeToggle));
      final theme = themeOf(tester);
      expect(theme, isNot(ThemeMode.system));

      await solve(tester, calculation);
      await tester.closeApp();
      await tester.startApp(folder);

      expect(find.text(calculation.result), findsOneWidget);
      expect(themeOf(tester), theme);

      await tester.closeApp();
    });

    testWidgets('starts and saves again when the saved data is damaged', (
      tester,
    ) async {
      final calculation = calculations.first;

      await tester.startApp(folder);
      await solve(tester, calculation);
      await tester.closeApp();

      final files = folder.listSync().whereType<File>().where(
        (file) => file.path.endsWith('.hive'),
      );
      await files.single.writeAsBytes(List.filled(200, 42));

      await tester.startApp(folder);
      expect(find.text(tester.l10n.homeHistoryEmpty), findsOneWidget);

      await solve(tester, calculation);
      await tester.closeApp();
      await tester.startApp(folder);

      expect(find.text(calculation.result), findsOneWidget);
      await tester.closeApp();
    });
  });
}
