import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/app/app.dart';
import 'package:solvo_app/core/navigation/navigation.dart';

import '../../utils/test_material_app.dart';
import '../../utils/tester_extension.dart';

void main() {
  Future<List<AppDestination>> pumpBar(
    WidgetTester tester, {
    required AppDestination selected,
    AppDestination lastSolver = AppDestination.polynomial,
  }) async {
    final selections = <AppDestination>[];
    tester.setWindowSize(phoneSize);
    await tester.pumpWidget(
      TestMaterialApp(
        child: AppBottomBar(
          selected: selected,
          lastSolver: lastSolver,
          onSelected: selections.add,
        ),
      ),
    );

    return selections;
  }

  Iterable<String> selectedLabels(WidgetTester tester) {
    return tester
        .widgetList<NavigationPill>(find.byType(NavigationPill))
        .where((pill) => pill.selected)
        .map((pill) => pill.label);
  }

  group('AppBottomBar', () {
    testWidgets('has five items, one of them for every solver', (tester) async {
      await pumpBar(tester, selected: AppDestination.home);
      final pills = tester.widgetList<NavigationPill>(
        find.byType(NavigationPill),
      );

      expect(
        pills.map((pill) => pill.label),
        ['Home', 'Solve', 'Plot', 'Matrix', 'Integral'],
      );
      expect(selectedLabels(tester), ['Home']);
    });

    testWidgets('selects the same item for every solver', (tester) async {
      for (final solver in AppDestination.inGroup(DestinationGroup.solve)) {
        await pumpBar(tester, selected: solver, lastSolver: solver);

        expect(selectedLabels(tester), ['Solve']);
      }
    });

    testWidgets('reports the tapped destination or the last solver', (
      tester,
    ) async {
      final selections = await pumpBar(
        tester,
        selected: AppDestination.home,
        lastSolver: AppDestination.system,
      );

      await tester.tap(find.text('Plot'));
      await tester.tap(find.text('Solve'));

      expect(selections, [AppDestination.plot, AppDestination.system]);
    });
  });
}
