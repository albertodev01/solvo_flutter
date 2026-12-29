import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  final cells = List<MatrixPosition>.generate(
    9,
    (index) => (row: index ~/ 3, column: index % 3),
  );
  late List<String> edits;
  late List<MatrixPosition> selections;
  late int done;

  setUp(() {
    edits = [];
    selections = [];
    done = 0;
  });

  Future<void> pumpBar(
    WidgetTester tester, {
    MatrixPosition position = (row: 0, column: 0),
    String text = '',
  }) async {
    await tester.pumpWidget(
      TestMaterialApp(
        child: MatrixEntryBar(
          cells: cells,
          position: position,
          label: 'Row ${position.row + 1}, column ${position.column + 1}',
          text: text,
          onEdited: edits.add,
          onSelected: selections.add,
          onDone: () => done++,
        ),
      ),
    );
    await tester.pump();
  }

  TextEditingController controllerOf(WidgetTester tester) {
    return tester.widget<TextField>(find.byType(TextField)).controller!;
  }

  group('MatrixEntryBar', () {
    testWidgets('opens the numeric keyboard with the text selected', (
      tester,
    ) async {
      await pumpBar(tester, text: '12');

      expect(find.text('Row 1, column 1'), findsOneWidget);
      expect(tester.testTextInput.hasAnyClients, isTrue);
      expect(
        tester.widget<TextField>(find.byType(TextField)).keyboardType,
        const TextInputType.numberWithOptions(decimal: true),
      );
      expect(
        controllerOf(tester).selection,
        const TextSelection(baseOffset: 0, extentOffset: 2),
      );
    });

    testWidgets('reports the edits', (tester) async {
      await pumpBar(tester);

      await tester.enterText(find.byType(TextField), '2');

      expect(edits, ['2']);
    });

    testWidgets('writes the symbols at the cursor', (tester) async {
      await pumpBar(tester, text: '32');
      controllerOf(tester).selection = const TextSelection.collapsed(offset: 1);

      await tester.tap(find.text('+'));
      expect(controllerOf(tester).text, '3+2');
      expect(controllerOf(tester).selection.baseOffset, 2);

      controllerOf(tester).selection = const TextSelection.collapsed(offset: 3);
      await tester.tap(find.text('i'));
      expect(edits, ['3+2', '3+2i']);
    });

    testWidgets('replaces the selected text with a symbol', (tester) async {
      await pumpBar(tester, text: '12');

      await tester.tap(find.text('π'));

      expect(edits, ['π']);
    });

    testWidgets('moves through the cells and wraps around', (tester) async {
      final previous = find.byIcon(Icons.chevron_left_rounded);
      final next = find.byIcon(Icons.chevron_right_rounded);

      await pumpBar(tester);
      await tester.tap(previous);
      await tester.tap(next);
      await pumpBar(tester, position: (row: 0, column: 2));
      await tester.tap(next);
      await pumpBar(tester, position: (row: 2, column: 2));
      await tester.tap(next);

      expect(selections, [
        (row: 2, column: 2),
        (row: 0, column: 1),
        (row: 1, column: 0),
        (row: 0, column: 0),
      ]);
    });

    testWidgets('shows the text of another cell when it changes', (
      tester,
    ) async {
      await pumpBar(tester, text: '1');
      await pumpBar(tester, position: (row: 1, column: 1), text: '-5');

      expect(find.text('Row 2, column 2'), findsOneWidget);
      expect(controllerOf(tester).text, '-5');
      expect(tester.testTextInput.hasAnyClients, isTrue);
    });

    testWidgets('is done with the button and the keyboard', (tester) async {
      await pumpBar(tester);

      await tester.tap(find.text(tester.l10n.matrixDoneAction));
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(done, 2);
    });

    testWidgets(
      'keeps the focus in the field when a key is tapped',
      (tester) async {
        await pumpBar(tester);

        await tester.tap(find.text('i'));
        await tester.pump();

        expect(tester.testTextInput.hasAnyClients, isTrue);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );
  });
}
