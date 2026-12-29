import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/integrals.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<List<IntegrationRule>> pumpList(
    WidgetTester tester, {
    IntegralSolution? solution,
  }) async {
    final selections = <IntegrationRule>[];
    await tester.pumpWidget(
      TestMaterialApp(
        child: RuleList(
          solution: solution,
          selected: IntegrationRule.simpson,
          onSelected: selections.add,
        ),
      ),
    );

    return selections;
  }

  group('RuleList', () {
    testWidgets('shows only the names before the first result', (tester) async {
      await pumpList(tester);

      expect(find.text(tester.l10n.integralRuleTitle), findsOneWidget);
      for (final rule in IntegrationRule.values) {
        expect(find.text(rule.label(tester.l10n)), findsOneWidget);
      }
      expect(find.textContaining('3.14'), findsNothing);
    });

    testWidgets('shows what each rule finds', (tester) async {
      final solution = solveIntegral();
      await pumpList(tester, solution: solution);

      for (final rule in IntegrationRule.values) {
        expect(find.text(solution.valueOf(rule)), findsOneWidget);
      }
    });

    testWidgets('reports the tapped rule', (tester) async {
      final selections = await pumpList(tester);

      await tester.tap(find.text(tester.l10n.integralAdaptiveRule));
      await tester.pumpAndSettle();

      expect(selections, [IntegrationRule.adaptive]);
    });

    testWidgets('announces which rule is selected', (tester) async {
      await pumpList(tester);

      expect(
        tester.getSemantics(find.text(tester.l10n.integralSimpsonRule)),
        isSemantics(isButton: true, isSelected: true),
      );
      expect(
        tester.getSemantics(find.text(tester.l10n.integralMidpointRule)),
        isSemantics(isButton: true, isSelected: false),
      );
    });
  });
}
