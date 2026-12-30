import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';
import 'package:solvo_ui/src/widgets/widgets.dart';

void main() {
  Future<SolvoTextField> pumpField(
    WidgetTester tester, {
    String text = '',
    bool showLabel = true,
    bool isNarrow = false,
    String? errorText,
    Color? fillColor,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: Scaffold(
          body: SolvoCompactTextField(
            label: 'x²',
            text: text,
            showLabel: showLabel,
            isNarrow: isNarrow,
            hintText: '0',
            errorText: errorText,
            fillColor: fillColor,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
          ),
        ),
      ),
    );
    return tester.widget(find.byType(SolvoTextField));
  }

  group('SolvoCompactTextField', () {
    testWidgets('has the label, the text and the hint', (tester) async {
      final field = await pumpField(tester, text: '1/3');

      expect(find.text('x²'), findsOneWidget);
      expect(find.text('1/3'), findsOneWidget);
      expect(field.hintText, '0');
      expect(field.errorText, isNull);
      expect(field.fillColor, isNull);
      expect(field.textAlign, TextAlign.center);
      expect(field.dense, isTrue);
    });

    testWidgets('can have the label only for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpField(tester, showLabel: false);

      expect(find.text('x²'), findsNothing);
      expect(find.bySemanticsLabel(RegExp('x²')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('has the given error and background', (tester) async {
      final field = await pumpField(
        tester,
        errorText: 'Not valid',
        fillColor: Colors.white,
      );

      expect(field.errorText, 'Not valid');
      expect(field.fillColor, Colors.white);
    });

    testWidgets('reports edits and the confirmation from the keyboard', (
      tester,
    ) async {
      final edits = <String>[];
      final submissions = <String>[];
      await pumpField(
        tester,
        onChanged: edits.add,
        onSubmitted: submissions.add,
      );

      await tester.enterText(find.byType(TextField), '3+2i');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(edits, ['3+2i']);
      expect(submissions, ['3+2i']);
    });

    testWidgets('shows a text that changed from outside', (tester) async {
      await pumpField(tester, text: '12');
      final field = await pumpField(tester);

      expect(field.controller?.text, '');
    });

    testWidgets('keeps the cursor in place while the user types', (
      tester,
    ) async {
      final controller = (await pumpField(tester, text: '12')).controller;
      controller?.value = const TextEditingValue(
        text: '132',
        selection: TextSelection.collapsed(offset: 2),
      );

      await pumpField(tester, text: '132');

      expect(controller?.text, '132');
      expect(controller?.selection.baseOffset, 2);
    });

    testWidgets('has smaller letters for longer texts', (tester) async {
      for (final (isNarrow, texts) in [
        (false, ['-1.25', '-1.5+22i', '-1.25+75i']),
        (true, ['3+2i', '-1+1.5i', '-1.5+22i']),
      ]) {
        final sizes = <double>[];
        for (final text in texts) {
          final field = await pumpField(tester, text: text, isNarrow: isNarrow);
          sizes.add(field.fontSize);
        }

        expect(sizes, [18, 15, 12], reason: 'isNarrow: $isNarrow');
      }
    });
  });
}
