import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/integrals.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpResult(WidgetTester tester, IntegralSolution? solution) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: IntegralResult(
          solution: solution,
          rule: IntegrationRule.midpoint,
        ),
      ),
    );
  }

  group('IntegralResult', () {
    testWidgets('says what to do before the first result', (tester) async {
      await pumpResult(tester, null);

      expect(find.text(tester.l10n.integralEmptyMessage), findsOneWidget);
      expect(find.byType(SolvoFeedback), findsNothing);
    });

    testWidgets('shows the integral and the value of the rule', (tester) async {
      await pumpResult(tester, solveIntegral());

      expect(find.text('∫ x·sin(x) dx from 0 to π'), findsOneWidget);
      expect(find.text('≈ 3.142854657'), findsOneWidget);
      expect(find.byType(SolvoFeedback), findsNothing);
    });

    testWidgets('warns when no rule can be trusted', (tester) async {
      await pumpResult(
        tester,
        solveIntegral(function: '1/x', lower: '-1', upper: '1'),
      );

      expect(find.text(tester.l10n.integralInaccurateTitle), findsOneWidget);
      expect(find.text(tester.l10n.integralInaccurateMessage), findsOneWidget);
    });

    testWidgets(
      'suggests what to do when only the selected rule may be wrong',
      (
        tester,
      ) async {
        await pumpResult(
          tester,
          solveIntegral(function: 'sin(x)^2', upper: '100'),
        );

        expect(find.text(tester.l10n.integralInaccurateTitle), findsOneWidget);
        expect(
          find.text(tester.l10n.integralInaccurateRuleMessage),
          findsOneWidget,
        );
      },
    );
  });
}
