import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_colors.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';
import 'package:solvo_ui/src/tokens/solvo_palette.dart';
import 'package:solvo_ui/src/widgets/solvo_text_field.dart';

void main() {
  const colors = SolvoColors.light();

  Future<void> pumpField(
    WidgetTester tester,
    SolvoTextField child, {
    SolvoTheme theme = const SolvoTheme(),
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme.toThemeData(),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  InputDecoration decoration(WidgetTester tester) {
    return tester.widget<TextField>(find.byType(TextField)).decoration!;
  }

  Color fill(WidgetTester tester) {
    final decorator = tester.widget<InputDecorator>(
      find.byType(InputDecorator),
    );

    return WidgetStateProperty.resolveAs(decorator.decoration.fillColor!, {
      if (decorator.isFocused) WidgetState.focused,
    });
  }

  group('SolvoTextField', () {
    testWidgets('reports edits and submissions', (tester) async {
      final changes = <String>[];
      final submissions = <String>[];
      await pumpField(
        tester,
        SolvoTextField(
          label: 'Equation',
          onChanged: changes.add,
          onSubmitted: submissions.add,
        ),
      );

      await tester.enterText(find.byType(TextField), 'x^2');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(changes, ['x^2']);
      expect(submissions, ['x^2']);
    });

    testWidgets('takes the focus only when asked to', (tester) async {
      await pumpField(tester, const SolvoTextField(label: 'Equation'));
      expect(tester.testTextInput.hasAnyClients, isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await pumpField(
        tester,
        const SolvoTextField(label: 'Equation', autofocus: true),
      );
      await tester.pump();

      expect(tester.testTextInput.hasAnyClients, isTrue);
    });

    testWidgets('shows the text of the controller', (tester) async {
      final controller = TextEditingController(text: 'sin(x)');
      addTearDown(controller.dispose);
      await pumpField(
        tester,
        SolvoTextField(label: 'Equation', controller: controller),
      );

      expect(find.text('sin(x)'), findsOneWidget);
    });

    testWidgets('keeps the prefix and suffix visible while empty', (
      tester,
    ) async {
      await pumpField(
        tester,
        const SolvoTextField(
          label: 'Equation',
          prefix: 'f(x) =',
          suffix: '= 0',
        ),
      );

      expect(find.text('f(x) =').hitTestable(), findsOneWidget);
      expect(find.text('= 0').hitTestable(), findsOneWidget);
    });

    testWidgets('never rewrites what was typed', (tester) async {
      await pumpField(tester, const SolvoTextField(label: 'Equation'));
      final field = tester.widget<TextField>(find.byType(TextField));

      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
      expect(field.smartDashesType, SmartDashesType.disabled);
      expect(field.smartQuotesType, SmartQuotesType.disabled);
    });

    testWidgets('turns white while focused', (tester) async {
      await pumpField(tester, const SolvoTextField(label: 'Equation'));

      expect(fill(tester), colors.background);

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();

      expect(fill(tester), SolvoPalette.white);
    });

    testWidgets('turns darker while focused in the dark theme', (tester) async {
      const dark = SolvoColors.dark();
      await pumpField(
        tester,
        const SolvoTextField(label: 'Equation'),
        theme: const SolvoTheme.dark(),
      );

      expect(fill(tester), dark.background);

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();

      expect(fill(tester), dark.surfaceFocused);
    });

    testWidgets('shows the error with the error border', (tester) async {
      await pumpField(
        tester,
        const SolvoTextField(label: 'Equation', errorText: 'Not valid'),
      );

      expect(find.text('Not valid'), findsOneWidget);
      expect(
        decoration(tester).errorBorder?.borderSide.color,
        colors.error,
      );
    });

    testWidgets('only announces the error when dense', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpField(
        tester,
        const SolvoTextField(
          label: 'Row 1, column 2',
          showLabel: false,
          errorText: 'Not valid',
          dense: true,
        ),
      );

      final InputDecoration(:enabledBorder, :focusedBorder) = decoration(
        tester,
      );
      expect(find.text('Not valid'), findsNothing);
      expect(enabledBorder?.borderSide.color, colors.error);
      expect(focusedBorder?.borderSide.color, colors.error);
      expect(
        tester.getSemantics(find.byType(TextField)),
        isSemantics(label: 'Row 1, column 2', hint: 'Not valid'),
      );
      handle.dispose();
    });

    testWidgets('has the usual borders when dense without errors', (
      tester,
    ) async {
      await pumpField(
        tester,
        const SolvoTextField(label: 'Cell', dense: true),
      );

      final InputDecoration(:enabledBorder, :focusedBorder) = decoration(
        tester,
      );
      expect(enabledBorder?.borderSide.color, colors.border);
      expect(focusedBorder?.borderSide.color, colors.accent);
    });

    testWidgets('has the given background without the focus', (tester) async {
      const field = SolvoTextField(label: 'Cell', fillColor: Colors.black);
      await pumpField(tester, field);
      expect(fill(tester), Colors.black);

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(fill(tester), colors.surfaceFocused);
    });

    testWidgets('has the text of the given size', (tester) async {
      await pumpField(tester, const SolvoTextField(label: 'Cell'));
      final field = find.byType(TextField);
      expect(tester.widget<TextField>(field).style?.fontSize, 18);

      await pumpField(
        tester,
        const SolvoTextField(label: 'Cell', fontSize: 12),
      );
      expect(tester.widget<TextField>(field).style?.fontSize, 12);
    });

    testWidgets('is as tall with small text when dense', (tester) async {
      final heights = <double>{};
      for (final fontSize in [18.0, 12.0]) {
        await pumpField(
          tester,
          SolvoTextField(label: 'Cell', dense: true, fontSize: fontSize),
        );
        heights.add(tester.getSize(find.byType(InputDecorator)).height);
      }

      expect(heights, hasLength(1));
    });

    testWidgets('takes the focus from the given node', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await pumpField(
        tester,
        SolvoTextField(label: 'Cell', focusNode: focusNode),
      );

      focusNode.requestFocus();
      await tester.pump();

      expect(tester.testTextInput.hasAnyClients, isTrue);
    });

    testWidgets('cannot be edited when disabled', (tester) async {
      await pumpField(
        tester,
        const SolvoTextField(label: 'n', prefix: 'n =', enabled: false),
      );

      expect(
        tester.widget<TextField>(find.byType(TextField)).enabled,
        isFalse,
      );
      expect(
        tester.widget<Text>(find.text('n =')).style?.color,
        colors.textDisabled,
      );
    });

    testWidgets('is announced with its label, visible or not', (tester) async {
      final handle = tester.ensureSemantics();

      for (final showLabel in [true, false]) {
        await pumpField(
          tester,
          SolvoTextField(label: 'Lower bound', showLabel: showLabel),
        );

        expect(
          find.text('Lower bound'),
          showLabel ? findsOneWidget : findsNothing,
        );
        expect(
          tester.getSemantics(find.byType(TextField)),
          isSemantics(label: 'Lower bound', isTextField: true),
        );
      }

      handle.dispose();
    });
  });
}
