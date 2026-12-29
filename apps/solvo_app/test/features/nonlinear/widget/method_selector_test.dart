import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  group('MethodSelector', () {
    testWidgets('shows every method and reports the tapped one', (
      tester,
    ) async {
      final selections = <RootMethod>[];
      await tester.pumpWidget(
        TestMaterialApp(
          child: MethodSelector(
            selected: RootMethod.brent,
            onSelected: selections.add,
          ),
        ),
      );

      final chips = tester.widgetList<SolvoChip>(find.byType(SolvoChip));
      expect(chips, hasLength(RootMethod.values.length));
      expect(chips.where((chip) => chip.selected!).single.label, 'Brent');
      expect(find.text(tester.l10n.nonlinearIntervalHint), findsOneWidget);

      await tester.tap(find.text('Ridders'));
      expect(selections, [RootMethod.ridders]);
    });
  });
}
