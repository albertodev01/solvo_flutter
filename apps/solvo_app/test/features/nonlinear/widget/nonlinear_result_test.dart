import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/nonlinear.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpResult(WidgetTester tester, NonlinearSolution? solution) {
    return tester.pumpWidget(
      TestMaterialApp(child: NonlinearResult(solution: solution)),
    );
  }

  group('NonlinearResult', () {
    testWidgets('says what to do before the first calculation', (tester) async {
      await pumpResult(tester, null);

      expect(find.text(tester.l10n.nonlinearEmptyMessage), findsOneWidget);
    });

    testWidgets('shows the root and how it was found', (tester) async {
      await pumpResult(tester, solveEquation());

      final tiles = tester.widgetList<SolvoValueTile>(
        find.byType(SolvoValueTile),
      );
      expect(tiles.map((tile) => (tile.label, tile.value)), [
        (tester.l10n.nonlinearRootLabel, '0.7390851332'),
        (tester.l10n.nonlinearStepsLabel, '4'),
        (tester.l10n.nonlinearConvergenceLabel, '2'),
        (tester.l10n.nonlinearEfficiencyLabel, '1.19'),
      ]);
      expect(tiles.map((tile) => tile.highlighted), [
        true,
        false,
        false,
        false,
      ]);
    });

    testWidgets('explains why there is no root', (tester) async {
      await pumpResult(tester, solveEquation(function: 'x^2 + 1'));

      final feedback = tester.widget<SolvoFeedback>(find.byType(SolvoFeedback));
      expect(feedback.variant, SolvoFeedbackVariant.warning);
      expect(feedback.title, tester.l10n.nonlinearNoRootTitle);
      expect(feedback.message, tester.l10n.nonlinearOutOfStepsMessage);
      expect(find.byType(SolvoValueTile), findsNothing);
    });
  });
}
