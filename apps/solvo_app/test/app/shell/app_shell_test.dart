import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/app/app.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../utils/test_material_app.dart';
import '../../utils/tester_extension.dart';

void main() {
  const childKey = GlobalObjectKey('child');

  Future<void> pumpShell(
    WidgetTester tester, {
    AppDestination selected = AppDestination.home,
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: AppShell(
          selected: selected,
          onSelected: (_) {},
          child: const SolvoTextField(key: childKey, label: 'field'),
        ),
      ),
    );
  }

  group('AppShell', () {
    testWidgets('has one kind of navigation for each window size', (
      tester,
    ) async {
      final navigation = {
        phoneSize: AppBottomBar,
        tabletSize: AppNavigationRail,
        desktopSize: AppSidebar,
      };

      for (final MapEntry(key: size, value: shown) in navigation.entries) {
        tester.setWindowSize(size);
        await pumpShell(tester);

        for (final type in navigation.values) {
          expect(
            find.byType(type),
            type == shown ? findsOneWidget : findsNothing,
          );
        }
      }
    });

    testWidgets('keeps what was typed when the window is resized', (
      tester,
    ) async {
      tester.setWindowSize(desktopSize);
      await pumpShell(tester);
      await tester.enterText(find.byType(TextField), 'x^2');

      for (final size in [tabletSize, phoneSize]) {
        tester.setWindowSize(size);
        await tester.pumpAndSettle();

        expect(find.text('x^2'), findsOneWidget);
      }
    });

    testWidgets('shows the solver tabs only on phones, above solvers', (
      tester,
    ) async {
      tester.setWindowSize(phoneSize);
      await pumpShell(tester, selected: AppDestination.system);
      expect(find.byType(SolverHeader), findsOneWidget);

      await pumpShell(tester, selected: AppDestination.plot);
      expect(find.byType(SolverHeader), findsNothing);

      tester.setWindowSize(tabletSize);
      await pumpShell(tester, selected: AppDestination.system);
      expect(find.byType(SolverHeader), findsNothing);
    });

    testWidgets('goes back to the last solver from the bottom bar', (
      tester,
    ) async {
      tester.setWindowSize(phoneSize);
      await tester.pumpSolvoApp(location: nonlinearPagePath);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeView), findsOneWidget);

      await tester.tap(find.text('Solve'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<SolverHeader>(find.byType(SolverHeader)).selected,
        AppDestination.nonlinear,
      );
    });

    testWidgets('switches solver from the tabs', (tester) async {
      tester.setWindowSize(phoneSize);
      await tester.pumpSolvoApp(location: polynomialPagePath);

      await tester.tap(find.text(tester.l10n.solverTabSystem));
      await tester.pumpAndSettle();

      expect(find.byType(SystemView), findsOneWidget);
    });
  });
}
