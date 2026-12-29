import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/result/result.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/systems.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, SystemSolution? solution) {
    return tester.pumpWidget(
      TestMaterialApp(child: SystemSolutionCard(solution: solution)),
    );
  }

  List<(String, String)> properties(WidgetTester tester) {
    return tester
        .widgetList<PropertyTile>(find.byType(PropertyTile))
        .map((tile) => (tile.label, tile.value))
        .toList();
  }

  group('SystemSolutionCard', () {
    testWidgets('says what to do without a solution', (tester) async {
      await pumpCard(tester, null);

      expect(find.text(tester.l10n.systemEmptyMessage), findsOneWidget);
      expect(find.byType(ResultTile), findsNothing);
    });

    testWidgets('has the unknowns and the properties of the system', (
      tester,
    ) async {
      final l10n = tester.l10n;
      await pumpCard(tester, solveSystem());

      final tiles = tester.widgetList<ResultTile>(find.byType(ResultTile));
      expect(tiles.map((tile) => tile.text), ['x₁ = 1', 'x₂ = 1']);
      expect(properties(tester), [
        (l10n.systemSolutionsLabel, l10n.systemOneSolution),
        (l10n.matrixRank, '2'),
        (l10n.matrixDeterminant, '11'),
        (l10n.systemResidualLabel, '0'),
      ]);
    });

    testWidgets('has the steps of the iterative methods', (tester) async {
      final l10n = tester.l10n;
      for (final (rows, dominant) in [
        (symmetricRows, l10n.matrixYes),
        (
          const [
            ['1', '2', '3'],
            ['0', '1', '1'],
          ],
          l10n.matrixNo,
        ),
      ]) {
        final solution = solveSystem(rows: rows, method: SystemMethod.jacobi);
        final steps = (solution.work as IterativeWork).stepCount;
        await pumpCard(tester, solution);

        expect(properties(tester).take(2), [
          (l10n.systemStepsLabel, '$steps'),
          (l10n.systemDominantLabel, dominant),
        ]);
      }
    });
  });
}
