import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/app/app.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../utils/tester_extension.dart';

void main() {
  /// Starts from the home page, with only [entry] in the history.
  Future<void> pumpHistory(WidgetTester tester, HistoryEntry entry) async {
    final storage = MemoryStorage();
    await HistoryRepository(
      storage: storage,
      onSaveError: Error.throwWithStackTrace,
    ).add(entry);
    await tester.pumpSolvoApp(storage: storage);
  }

  Future<void> openEntry(WidgetTester tester) async {
    final button = find.byIcon(Icons.arrow_forward_rounded);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> goTo(WidgetTester tester, String destination) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AppSidebar),
        matching: find.text(destination),
      ),
    );
    await tester.pumpAndSettle();
  }

  String? textAt(WidgetTester tester, int index) {
    final field = tester.widget<TextField>(find.byType(TextField).at(index));
    return field.controller?.text;
  }

  // The plus sign has a meaning in links, so it must be escaped.
  const integral = HistoryEntry(
    tool: 'integral',
    input: '∫ x·sin(x)+1 dx, [0, π]',
    result: '≈ 6.2831853072',
    parameters: {
      'f': 'x * sin(x)+1',
      'a': '0',
      'b': 'pi',
      'rule': 'adaptive',
      'n': '8',
    },
  );

  group('AppRouter', () {
    test('starts from the home page by default', () {
      expect(AppRouter().initialLocation, homePagePath);
      expect(AppRouter().routerConfig, isA<GoRouter>());
    });

    test('has one branch for each destination, in the same order', () {
      final shell = AppRouter().routes.single as StatefulShellRoute;
      final paths = shell.branches.map(
        (branch) => (branch.routes.single as GoRoute).path,
      );

      expect(paths, AppDestination.values.map((value) => value.path));
    });

    testWidgets('opens the nonlinear equations from their link', (
      tester,
    ) async {
      await tester.pumpSolvoApp(location: nonlinearPagePath);

      expect(find.byType(NonlinearView), findsOneWidget);
    });

    testWidgets('opens the polynomials from their link', (tester) async {
      await tester.pumpSolvoApp(location: polynomialPagePath);

      expect(find.byType(PolynomialView), findsOneWidget);
    });

    testWidgets('opens the function plot from its link', (tester) async {
      await tester.pumpSolvoApp(location: plotPagePath);

      expect(find.byType(PlotView), findsOneWidget);
    });

    testWidgets('opens the matrices from their link', (tester) async {
      await tester.pumpSolvoApp(location: matrixPagePath);

      expect(find.byType(MatrixView), findsOneWidget);
    });

    testWidgets('opens the integrals from their link', (tester) async {
      await tester.pumpSolvoApp(location: integralPagePath);

      expect(find.byType(IntegralView), findsOneWidget);
    });

    testWidgets('opens the systems from their link', (tester) async {
      await tester.pumpSolvoApp(location: systemPagePath);

      expect(find.byType(SystemView), findsOneWidget);
    });

    testWidgets('opens a tool from its card on the home page', (tester) async {
      tester.setWindowSize(desktopSize);
      await tester.pumpSolvoApp();

      await tester.tap(find.byType(ToolCard).first);
      await tester.pumpAndSettle();

      expect(find.byType(HomeView), findsNothing);
      expect(find.text('Polynomial equations'), findsOneWidget);
    });

    testWidgets('does not build the hidden home page after a calculation', (
      tester,
    ) async {
      tester.setWindowSize(desktopSize);
      await tester.pumpSolvoApp();

      await goTo(tester, tester.l10n.destinationMatrix);
      final history = find.byType(HistoryList, skipOffstage: false);
      final before = tester.widget(history);

      for (final (index, text) in ['4', '1', '1', '3'].indexed) {
        await tester.enterText(find.byType(TextField).at(index), text);
      }

      await tester.tap(find.text(tester.l10n.matrixSubmitAction));
      await tester.pumpAndSettle();

      expect(find.byType(MatrixDecompositions), findsOneWidget);
      expect(tester.widget(history), same(before));

      await goTo(tester, tester.l10n.destinationHome);
      expect(find.text('[4, 1; 1, 3]'), findsOneWidget);
    });

    testWidgets('shows on the home page what the tools calculate, also after a '
        'restart', (tester) async {
      final storage = MemoryStorage();
      const input = '∫ x·sin(x) dx, [0, π]';
      tester.setWindowSize(desktopSize);

      // The home page isn't built until it is opened for the first time.
      await tester.pumpSolvoApp(location: integralPagePath, storage: storage);
      for (final (index, text) in ['x * sin(x)', '0', 'pi'].indexed) {
        await tester.enterText(find.byType(TextField).at(index), text);
      }
      await tester.tap(find.text(tester.l10n.integralSubmitAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text(tester.l10n.destinationHome));
      await tester.pumpAndSettle();
      expect(find.text(input), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpSolvoApp(storage: storage);
      expect(find.text(input), findsOneWidget);
    });

    testWidgets('opens a past integral with its results', (tester) async {
      tester.setWindowSize(desktopSize);
      await pumpHistory(tester, integral);

      await openEntry(tester);

      expect(textAt(tester, 0), 'x * sin(x)+1');
      expect(textAt(tester, 1), '0');
      expect(textAt(tester, 2), 'pi');
      expect(
        tester.widget<IntervalsSlider>(find.byType(IntervalsSlider)).intervals,
        8,
      );
      expect(find.text(integral.result), findsOneWidget);
    });

    testWidgets('opens a past matrix with its results', (tester) async {
      tester.setWindowSize(desktopSize);
      await pumpHistory(
        tester,
        const HistoryEntry(
          tool: 'matrix',
          input: '[0.5, 2.5; 0, 3+2i]',
          result: 'det = 1.5 + i',
          parameters: {'size': '2', 'cells': '1/2;2,5;;3+2i'},
        ),
      );

      await openEntry(tester);

      final texts = List.generate(4, (index) => textAt(tester, index));
      expect(texts, ['1/2', '2,5', '', '3+2i']);
      expect(find.byType(MatrixDecompositions), findsOneWidget);
    });

    testWidgets('opens a past system with its results', (tester) async {
      tester.setWindowSize(desktopSize);
      await pumpHistory(
        tester,
        const HistoryEntry(
          tool: 'system',
          input: '[4, 1 | 5; 1, 3 | 4]',
          result: 'x = (1, 1)',
          parameters: {
            'size': '2',
            'cells': '4;1;5;1;3;4',
            'method': 'sor',
            'w': '1.2',
            'tol': '1e-12',
            'n': '30',
            'x0': ';2',
          },
        ),
      );

      await openEntry(tester);

      final texts = List.generate(11, (index) => textAt(tester, index));
      expect(texts, [
        ...['4', '1', '5', '1', '3', '4'],
        ...['1.2', '1e-12', '30'],
        ...['', '2'],
      ]);
      expect(find.text('x₁ = 1'), findsOneWidget);
      expect(find.byType(StepTable), findsOneWidget);
    });

    testWidgets('opens a past polynomial equation with its results', (
      tester,
    ) async {
      tester.setWindowSize(desktopSize);
      await pumpHistory(
        tester,
        const HistoryEntry(
          tool: 'polynomial',
          input: 'x² + 1 = 0',
          result: 'i, -i',
          parameters: {'c': '1;;1'},
        ),
      );

      await openEntry(tester);

      final texts = List.generate(3, (index) => textAt(tester, index));
      expect(texts, ['1', '', '1']);
      expect(find.text('x₁ = i'), findsOneWidget);
    });

    testWidgets('saves a root on the home page and opens it again', (
      tester,
    ) async {
      const input = 'x^2 - 2 = 0, [0, 2]';
      const root = '1.414213562';
      tester.setWindowSize(desktopSize);
      await tester.pumpSolvoApp(location: nonlinearPagePath);

      await tester.tap(find.text(tester.l10n.nonlinearBrentMethod));
      await tester.pumpAndSettle();
      for (final (index, text) in ['x^2 - 2', '0', '2'].indexed) {
        await tester.enterText(find.byType(TextField).at(index), text);
      }
      await tester.tap(find.text(tester.l10n.nonlinearSubmitAction));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'x');
      await goTo(tester, tester.l10n.destinationHome);
      expect(find.text(input), findsOneWidget);
      expect(find.text('x ≈ $root'), findsOneWidget);

      await openEntry(tester);

      final texts = List.generate(5, (index) => textAt(tester, index));
      expect(texts, ['x^2 - 2', '0', '2', '1e-10', '50']);
      expect(
        tester.widget<NonlinearForm>(find.byType(NonlinearForm)).method,
        RootMethod.brent,
      );
      expect(
        tester
            .widget<NonlinearResult>(find.byType(NonlinearResult))
            .solution
            ?.rootText,
        root,
      );
    });

    testWidgets('has the results from the first frame of a past calculation', (
      tester,
    ) async {
      const matrix = HistoryEntry(
        tool: 'matrix',
        input: '[1, 2; 3, 4]',
        result: 'det = -2',
        parameters: {'size': '2', 'cells': '1;2;3;4'},
      );
      const nonlinear = HistoryEntry(
        tool: 'nonlinear',
        input: 'x - 1 = 0, x₀ = 3',
        result: 'x ≈ 1',
        parameters: {'f': 'x - 1', 'a': '3'},
      );
      tester.setWindowSize(desktopSize);

      for (final (entry, results) in [
        (integral, find.byType(RuleTable)),
        (matrix, find.byType(MatrixDecompositions)),
        (nonlinear, find.byType(GuessTable)),
      ]) {
        await pumpHistory(tester, entry);
        final button = find.byIcon(Icons.arrow_forward_rounded);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pump();

        expect(results, findsOneWidget);

        // Starts the next iteration with a new application and router.
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('keeps the edits of an open calculation until it is opened '
        'again', (tester) async {
      tester.setWindowSize(desktopSize);
      await pumpHistory(tester, integral);
      await openEntry(tester);
      await tester.enterText(find.byType(TextField).first, 'x');

      await goTo(tester, tester.l10n.destinationHome);
      await goTo(tester, tester.l10n.destinationIntegral);
      expect(textAt(tester, 0), 'x');

      await goTo(tester, tester.l10n.destinationHome);
      await openEntry(tester);
      expect(textAt(tester, 0), 'x * sin(x)+1');
      expect(find.text(integral.result), findsOneWidget);
    });

    testWidgets('replaces what was typed in the tool', (tester) async {
      tester.setWindowSize(desktopSize);
      await pumpHistory(tester, integral);
      await tester.tap(find.byType(ToolCard).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'x');
      await goTo(tester, tester.l10n.destinationHome);

      await openEntry(tester);

      expect(textAt(tester, 0), 'x * sin(x)+1');
    });

    testWidgets('opens a calculation from its link', (tester) async {
      tester.setWindowSize(desktopSize);
      await tester.pumpSolvoApp(location: '/integrals?f=x%2B1&a=0&b=2');

      expect(textAt(tester, 0), 'x+1');
      expect(find.text('≈ 4'), findsOneWidget);
    });

    testWidgets('saves a calculation opened from a link only when the user '
        'submits it', (tester) async {
      tester.setWindowSize(desktopSize);

      for (final (location, results, submitAction) in [
        (
          '$integralPagePath?f=x%2B1&a=0&b=2',
          find.byType(RuleTable),
          tester.l10n.integralSubmitAction,
        ),
        (
          '$matrixPagePath?size=2&cells=1;2;3;4',
          find.byType(MatrixDecompositions),
          tester.l10n.matrixSubmitAction,
        ),
        (
          '$nonlinearPagePath?f=x-1&a=3',
          find.byType(GuessTable),
          tester.l10n.nonlinearSubmitAction,
        ),
        (
          '$polynomialPagePath?c=1;;1',
          find.text('x₁ = i'),
          tester.l10n.polynomialSubmitAction,
        ),
        (
          '$systemPagePath?size=2&cells=4;1;5;1;3;4',
          find.text('x₁ = 1'),
          tester.l10n.systemSubmitAction,
        ),
      ]) {
        final storage = MemoryStorage();
        await tester.pumpSolvoApp(location: location, storage: storage);
        expect(results, findsOneWidget, reason: location);
        expect(storage.read('history'), isNull, reason: location);

        final submit = find.text(submitAction);
        await tester.ensureVisible(submit);
        await tester.pumpAndSettle();
        await tester.tap(submit);
        await tester.pumpAndSettle();
        expect(storage.read('history'), hasLength(1), reason: location);

        // Starts the next iteration with a new application and router.
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('keeps the order of the history when a past calculation is '
        'opened', (tester) async {
      const newest = HistoryEntry(
        tool: 'polynomial',
        input: 'x² + 1 = 0',
        result: 'i, -i',
        parameters: {'c': '1;;1'},
      );
      final storage = MemoryStorage();
      final repository = HistoryRepository(
        storage: storage,
        onSaveError: Error.throwWithStackTrace,
      );
      await repository.add(integral);
      await repository.add(newest);
      tester.setWindowSize(desktopSize);
      await tester.pumpSolvoApp(storage: storage);

      final button = find.byIcon(Icons.arrow_forward_rounded).last;
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text(integral.result), findsOneWidget);

      await goTo(tester, tester.l10n.destinationHome);
      final items = tester.widget<HistoryList>(find.byType(HistoryList)).items;
      expect(items.map((item) => item.entry), [newest, integral]);
    });

    testWidgets('shows the error page for an unknown link', (tester) async {
      await tester.pumpSolvoApp(location: '/unknown');

      expect(find.byType(ErrorView), findsOneWidget);
    });
  });
}
