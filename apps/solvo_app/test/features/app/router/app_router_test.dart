import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_app/features/plot/plot.dart';

import '../../../utils/tester_extension.dart';

void main() {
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

    testWidgets('opens the tools to come from their link', (tester) async {
      const ready = {
        AppDestination.home,
        AppDestination.plot,
        AppDestination.matrix,
        AppDestination.integral,
      };
      final tools = AppDestination.values.where(
        (value) => !ready.contains(value),
      );

      for (final tool in tools) {
        await tester.pumpSolvoApp(location: tool.path);

        expect(
          tester.widget<ComingSoonView>(find.byType(ComingSoonView)),
          isA<ComingSoonView>().having(
            (view) => view.destination,
            'destination',
            tool,
          ),
        );

        // Starts the next iteration with a new application and router.
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('opens a tool from its card on the home page', (tester) async {
      tester.setWindowSize(desktopSize);
      await tester.pumpSolvoApp();

      await tester.tap(find.byType(ToolCard).first);
      await tester.pumpAndSettle();

      expect(find.byType(HomeView), findsNothing);
      expect(find.text('Polynomial equations'), findsOneWidget);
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

    testWidgets('shows the error page for an unknown link', (tester) async {
      await tester.pumpSolvoApp(location: '/unknown');

      expect(find.byType(ErrorView), findsOneWidget);
    });
  });
}
