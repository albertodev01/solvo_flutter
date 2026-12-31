import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../utils/test_material_app.dart';
import '../../utils/tester_extension.dart';

void main() {
  late List<String> edits;
  late int selections;
  late int submissions;

  setUp(() {
    edits = [];
    selections = 0;
    submissions = 0;
  });

  Future<void> pumpCell(
    WidgetTester tester, {
    required bool isButton,
    String text = '7',
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: MatrixCell(
          label: 'Row 1, column 1',
          text: text,
          isSelected: true,
          isInvalid: true,
          onEdited: edits.add,
          onSelected: isButton ? () => selections++ : null,
          onSubmitted: () => submissions++,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  group('MatrixCell', () {
    testWidgets('is a field when the user types in it', (tester) async {
      await pumpCell(tester, isButton: false);

      await tester.enterText(find.byType(TextField), '2');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(
        tester.widget<SolvoCompactTextField>(
          find.byType(SolvoCompactTextField),
        ),
        isA<SolvoCompactTextField>()
            .having((cell) => cell.label, 'label', 'Row 1, column 1')
            .having((cell) => cell.text, 'text', '7')
            .having(
              (cell) => cell.errorText,
              'errorText',
              tester.l10n.matrixInvalidCell,
            )
            .having((cell) => cell.fillColor, 'fillColor', Colors.white),
      );
      expect(edits, ['2']);
      expect(submissions, 1);
    });

    testWidgets('explains an ambiguous comma', (tester) async {
      await pumpCell(tester, isButton: false, text: '1,000');

      final field = tester.widget<SolvoCompactTextField>(
        find.byType(SolvoCompactTextField),
      );
      expect(field.errorText, tester.l10n.ambiguousCommaError);
    });

    testWidgets('is a button when the user can select it', (tester) async {
      await pumpCell(tester, isButton: true);

      await tester.tap(find.byType(MatrixCellButton));

      expect(find.byType(SolvoCompactTextField), findsNothing);
      expect(
        tester.widget<MatrixCellButton>(find.byType(MatrixCellButton)),
        isA<MatrixCellButton>()
            .having((cell) => cell.label, 'label', 'Row 1, column 1')
            .having((cell) => cell.text, 'text', '7')
            .having((cell) => cell.isSelected, 'isSelected', isTrue)
            .having((cell) => cell.isInvalid, 'isInvalid', isTrue)
            .having((cell) => cell.fillColor, 'fillColor', Colors.white),
      );
      expect(selections, 1);
    });
  });
}
