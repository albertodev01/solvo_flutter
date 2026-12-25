import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  group('FunctionsCard', () {
    testWidgets('adds the function typed in the field', (
      tester,
    ) async {
      final added = <String>[];
      await tester.pumpWidget(
        TestMaterialApp(
          child: FunctionsCard(
            list: FunctionList(
              functions: const [],
              onChanged: (_, _) {},
              onVisibilityToggled: (_) {},
              onRemoved: (_) {},
            ),
            onAdded: added.add,
          ),
        ),
      );
      expect(find.text(tester.l10n.plotFunctionsTitle), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'x');
      await tester.pump();
      await tester.tap(find.byType(SolvoButton));

      expect(added, ['x']);
    });
  });
}
