import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  late List<String> edits;
  late int submissions;

  setUp(() {
    edits = [];
    submissions = 0;
  });

  Future<SolvoTextField> pumpCell(
    WidgetTester tester, {
    String text = '',
    bool isInvalid = false,
    Color? fillColor,
  }) async {
    await tester.pumpWidget(
      TestMaterialApp(
        child: MatrixCellField(
          label: 'Row 1, column 1',
          text: text,
          isInvalid: isInvalid,
          onEdited: edits.add,
          onSubmitted: () => submissions++,
          fillColor: fillColor,
        ),
      ),
    );

    return tester.widget<SolvoTextField>(find.byType(SolvoTextField));
  }

  group('MatrixCellField', () {
    testWidgets('starts from the given text', (tester) async {
      await pumpCell(tester, text: '3+2i');

      expect(find.text('3+2i'), findsOneWidget);
    });

    testWidgets('reports edits and submissions', (tester) async {
      await pumpCell(tester);

      await tester.enterText(find.byType(TextField), '-2');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(edits, ['-2']);
      expect(submissions, 1);
    });

    testWidgets('has an error only when it is not valid', (tester) async {
      expect((await pumpCell(tester)).errorText, isNull);
      expect(
        (await pumpCell(tester, isInvalid: true)).errorText,
        tester.l10n.matrixInvalidCell,
      );
    });

    testWidgets('has the given background', (tester) async {
      expect((await pumpCell(tester)).fillColor, isNull);
      expect(
        (await pumpCell(tester, fillColor: Colors.white)).fillColor,
        Colors.white,
      );
    });

    testWidgets('has smaller letters for longer texts', (tester) async {
      final sizes = <double>[];
      for (final text in ['3+2i', '-1+1.5i', '-1.25+0.75i']) {
        sizes.add((await pumpCell(tester, text: text)).fontSize);
      }

      expect(sizes, [18, 15, 12]);
    });
  });
}
