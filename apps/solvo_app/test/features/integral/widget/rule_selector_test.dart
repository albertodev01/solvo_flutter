import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  group('RuleSelector', () {
    testWidgets('shows every rule and reports the tapped one', (tester) async {
      final selections = <IntegrationRule>[];
      await tester.pumpWidget(
        TestMaterialApp(
          child: RuleSelector(
            selected: IntegrationRule.midpoint,
            onSelected: selections.add,
          ),
        ),
      );

      final control = tester.widget<SolvoSegmentedControl<IntegrationRule>>(
        find.byType(SolvoSegmentedControl<IntegrationRule>),
      );
      expect(control.selected, IntegrationRule.midpoint);
      expect(
        control.segments.map((segment) => segment.value),
        IntegrationRule.values,
      );

      await tester.tap(find.text(tester.l10n.integralTrapezoidRule));
      expect(selections, [IntegrationRule.trapezoid]);
    });
  });
}
