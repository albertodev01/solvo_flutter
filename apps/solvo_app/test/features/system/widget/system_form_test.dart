import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  const known = (row: 1, column: SystemState.knownColumn);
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
        child: SystemForm(
          size: 2,
          positions: const SystemState().positions,
          cells: {known: text},
          invalidCells: invalidCells,
          selectedCell: hasButtons ? known : null,
          onSizeChanged: sizes.add,
          onCellEdited: (position, text) => edits.add((position, text)),
          onCellSelected: hasButtons ? selections.add : null,
          onSubmitted: () => submissions++,
        ),
      ),
    );
  }

  List<MatrixCell> cells(WidgetTester tester) {
    return tester.widgetList<MatrixCell>(find.byType(MatrixCell)).toList();
  }

  group('SystemForm', () {
    testWidgets('has the augmented matrix with the names of the columns', (
      tester,
    ) async {
      await pumpForm(tester);

      final grid = tester.widget<MatrixGrid>(find.byType(MatrixGrid));
      expect(grid.headers, ['x₁', 'x₂', 'b']);
      expect(grid.isAugmented, isTrue);
      expect(cells(tester).map((cell) => cell.label), [
        'Row 1, column 1',
        'Row 1, column 2',
        'Known value 1',
        'Row 2, column 1',
        'Row 2, column 2',
        'Known value 2',
      ]);
      expect(cells(tester).last.text, '7');
    });

    testWidgets('has another background for the known values', (tester) async {
      await pumpForm(tester);

      final color = const SolvoColors.light().surfaceFocused;
      expect(cells(tester).map((cell) => cell.fillColor), [
        ...[null, null, color],
        ...[null, null, color],
      ]);
    });

    testWidgets('reports the edits and the keyboard action', (tester) async {
      await pumpForm(tester);

      await tester.enterText(find.byType(TextField).at(1), '2');
      await tester.enterText(find.byType(TextField).last, '3i');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(edits, [((row: 0, column: 1), '2'), (known, '3i')]);
      expect(submissions, 1);
    });

    testWidgets('reports the tapped size', (tester) async {
      await pumpForm(tester);

      await tester.tap(find.text('5 x 5'));

      expect(sizes, [5]);
    });

    testWidgets('has buttons when cells can be selected', (tester) async {
      await pumpForm(tester, hasButtons: true);

      await tester.tap(find.byType(MatrixCellButton).first);

      expect(find.byType(SolvoCompactTextField), findsNothing);
      expect(find.text(tester.l10n.matrixTapHint), findsOneWidget);
      expect(cells(tester).map((cell) => cell.isSelected), [
        ...List.filled(5, false),
        true,
      ]);
      expect(selections, [(row: 0, column: 0)]);
    });

    testWidgets('marks the cells that are not valid', (tester) async {
      await pumpForm(tester, invalidCells: const {known});

      expect(cells(tester).map((cell) => cell.isInvalid), [
        ...List.filled(5, false),
        true,
      ]);
      expect(find.text(tester.l10n.matrixInvalidTitle), findsOneWidget);
    });

    testWidgets('explains an ambiguous comma', (tester) async {
      await pumpForm(tester, invalidCells: const {known}, text: '1,000');

      expect(find.text(tester.l10n.ambiguousCommaMessage), findsOneWidget);
    });
  });
}
