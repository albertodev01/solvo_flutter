import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/integrals.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  group('RuleTable', () {
    testWidgets('compares every rule with the selected one', (tester) async {
      const selected = IntegrationRule.midpoint;
      final solution = solveIntegral();
      await tester.pumpWidget(
        TestMaterialApp(
          child: RuleTable(solution: solution, selected: selected),
        ),
      );

      expect(find.text('Midpoint (selected)'), findsOneWidget);
      expect(
        find.text(tester.l10n.integralGapHeader('Midpoint')),
        findsOneWidget,
      );
      for (final rule in IntegrationRule.values) {
        expect(find.text(solution.valueOf(rule)), findsOneWidget);
        expect(
          find.text(solution.gapOf(rule, reference: selected)),
          findsWidgets,
        );
      }
    });
  });
}
