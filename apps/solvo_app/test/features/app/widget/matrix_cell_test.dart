import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';

void main() {
  late List<String> edits;
  late int selections;
  late int submissions;

  setUp(() {
    edits = [];
    selections = 0;
    submissions = 0;
  });

  Future<void> pumpCell(WidgetTester tester, {required bool isButton}) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: MatrixCell(
          label: 'Row 1, column 1',
          text: '7',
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
        tester.widget<MatrixCellField>(find.byType(MatrixCellField)),
        isA<MatrixCellField>()
            .having((cell) => cell.label, 'label', 'Row 1, column 1')
            .having((cell) => cell.text, 'text', '7')
            .having((cell) => cell.isInvalid, 'isInvalid', isTrue)
            .having((cell) => cell.fillColor, 'fillColor', Colors.white),
      );
      expect(edits, ['2']);
      expect(submissions, 1);
    });

    testWidgets('is a button when the user can select it', (tester) async {
      await pumpCell(tester, isButton: true);

      await tester.tap(find.byType(MatrixCellButton));

      expect(find.byType(MatrixCellField), findsNothing);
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
