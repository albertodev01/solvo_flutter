import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  const last = (row: 1, column: 1);
  late List<int> sizes;
  late List<(MatrixPosition, String)> edits;
  late List<MatrixPosition> selections;
  late int submissions;

  setUp(() {
    sizes = [];
    edits = [];
    selections = [];
    submissions = 0;
  });

  Future<void> pumpForm(
    WidgetTester tester, {
    bool hasButtons = false,
    Set<MatrixPosition> invalidCells = const {},
    String text = '7',
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: MatrixForm(
          size: 2,
          cells: {last: text},
          invalidCells: invalidCells,
          selectedCell: hasButtons ? last : null,
          onSizeChanged: sizes.add,
          onCellEdited: (position, text) => edits.add((position, text)),
          onCellSelected: hasButtons ? selections.add : null,
          onSubmitted: () => submissions++,
        ),
      ),
    );
  }

  group('MatrixForm', () {
    testWidgets('has one field for each cell', (tester) async {
      await pumpForm(tester);

      expect(find.byType(SolvoCompactTextField), findsNWidgets(4));
      expect(find.byType(MatrixCellButton), findsNothing);
      expect(find.widgetWithText(SolvoCompactTextField, '7'), findsOneWidget);
      expect(find.text(tester.l10n.matrixInputHint), findsOneWidget);
    });

    testWidgets('reports the edits of each cell', (tester) async {
      await pumpForm(tester);

      await tester.enterText(find.byType(TextField).at(1), '2');
      await tester.enterText(find.byType(TextField).at(2), '3i');

      expect(edits, [
        ((row: 0, column: 1), '2'),
        ((row: 1, column: 0), '3i'),
      ]);
    });

    testWidgets('has buttons when cells can be selected', (tester) async {
      await pumpForm(tester, hasButtons: true);
      expect(find.byType(SolvoCompactTextField), findsNothing);
      expect(find.text(tester.l10n.matrixTapHint), findsOneWidget);
      expect(
        tester
            .widgetList<MatrixCellButton>(find.byType(MatrixCellButton))
            .map((button) => button.isSelected),
        [false, false, false, true],
      );

      await tester.tap(find.byType(MatrixCellButton).at(2));
      expect(selections, [(row: 1, column: 0)]);
    });

    testWidgets('reports the new size', (tester) async {
      await pumpForm(tester);

      for (final size in ['3 x 3', '4 x 4', '5 x 5']) {
        await tester.tap(find.text(size));
      }

      expect(sizes, [3, 4, 5]);
    });

    testWidgets('has a single orange button that submits', (tester) async {
      await pumpForm(tester);
      final button = tester.widget<SolvoButton>(find.byType(SolvoButton));
      expect(button.variant, SolvoButtonVariant.accent);

      await tester.tap(find.text(tester.l10n.matrixSubmitAction));
      await tester.showKeyboard(find.byType(TextField).first);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(submissions, 2);
    });

    testWidgets('has one message for all the errors', (tester) async {
      await pumpForm(tester, invalidCells: {last, (row: 0, column: 0)});

      expect(find.byType(SolvoFeedback), findsOneWidget);
      expect(find.text(tester.l10n.matrixInvalidTitle), findsOneWidget);
      expect(find.text(tester.l10n.matrixInputHint), findsNothing);
      expect(
        tester
            .widgetList<SolvoCompactTextField>(
              find.byType(SolvoCompactTextField),
            )
            .map((field) => field.errorText != null),
        [true, false, false, true],
      );
    });

    testWidgets('explains an ambiguous comma', (tester) async {
      await pumpForm(tester, invalidCells: const {last}, text: '1,000');

      expect(find.text(tester.l10n.ambiguousCommaMessage), findsOneWidget);
    });
  });
}
