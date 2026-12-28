import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<SolvoTextField> pumpField(
    WidgetTester tester, {
    String text = '',
    String? hintText = '0',
    bool isInvalid = false,
    ValueChanged<String>? onEdited,
    VoidCallback? onSubmitted,
  }) async {
    await tester.pumpWidget(
      TestMaterialApp(
        child: Center(
          child: CoefficientField(
            label: 'x²',
            text: text,
            hintText: hintText,
            isInvalid: isInvalid,
            onEdited: onEdited ?? (_) {},
            onSubmitted: onSubmitted ?? () {},
          ),
        ),
      ),
    );
    return tester.widget(find.byType(SolvoTextField));
  }

  group('CoefficientField', () {
    testWidgets('has the label, the text and the hint', (tester) async {
      final field = await pumpField(tester, text: '1/3');

      expect(find.text('x²'), findsOneWidget);
      expect(find.text('1/3'), findsOneWidget);
      expect(field.hintText, '0');
      expect(field.errorText, isNull);
    });

    testWidgets('has an error when it is not valid', (tester) async {
      final field = await pumpField(tester, text: 'a', isInvalid: true);

      expect(field.errorText, tester.l10n.polynomialInvalidCoefficient);
    });

    testWidgets('reports edits and the confirmation from the keyboard', (
      tester,
    ) async {
      final edits = <String>[];
      var submissions = 0;
      await pumpField(
        tester,
        onEdited: edits.add,
        onSubmitted: () => submissions++,
      );

      await tester.enterText(find.byType(TextField), '3+2i');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(edits, ['3+2i']);
      expect(submissions, 1);
    });

    testWidgets('shows a text that changed from outside', (tester) async {
      await pumpField(tester, text: '12');
      final field = await pumpField(tester);

      expect(field.controller?.text, '');
    });

    testWidgets('has smaller digits in long texts', (tester) async {
      final sizes = <double?>[];
      for (final text in ['12', '1.5+2i', '1.25+3.75i']) {
        sizes.add((await pumpField(tester, text: text)).fontSize);
      }

      expect(sizes, [18, 15, 12]);
    });
  });
}
