import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';

void main() {
  Future<List<String>> pumpAdder(WidgetTester tester) async {
    final added = <String>[];
    await tester.pumpWidget(
      TestMaterialApp(child: FunctionAdder(onAdded: added.add)),
    );

    return added;
  }

  group('FunctionAdder', () {
    testWidgets('adds the typed function and clears the field', (tester) async {
      final added = await pumpAdder(tester);

      await tester.enterText(find.byType(TextField), ' x^2 ');
      await tester.pump();
      await tester.tap(find.byType(SolvoButton));

      expect(added, ['x^2']);
      expect(find.text(' x^2 '), findsNothing);
    });

    testWidgets('adds the function confirmed from the keyboard', (
      tester,
    ) async {
      final added = await pumpAdder(tester);

      await tester.enterText(find.byType(TextField), 'x');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(added, ['x']);
    });

    testWidgets('does not add an empty function', (tester) async {
      final added = await pumpAdder(tester);

      await tester.enterText(find.byType(TextField), '  ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(added, isEmpty);
      expect(
        tester.widget<SolvoButton>(find.byType(SolvoButton)).onPressed,
        isNull,
      );
    });
  });
}
