import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/plot/plot.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<List<String>> pumpField(
    WidgetTester tester,
    PlotFunction function,
  ) async {
    final calls = <String>[];
    await tester.pumpWidget(
      TestMaterialApp(
        child: FunctionField(
          function: function,
          number: 3,
          onChanged: calls.add,
          onVisibilityToggled: () => calls.add('visibility'),
          onRemoved: () => calls.add('removed'),
        ),
      ),
    );
    await tester.pump();

    return calls;
  }

  group('FunctionField', () {
    testWidgets('reports edits and taps on the buttons', (tester) async {
      final calls = await pumpField(
        tester,
        PlotFunction(id: 0, text: 'sin(x)', colorIndex: 0),
      );
      expect(find.text('sin(x)'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'cos(x)');
      await tester.tap(find.byTooltip(tester.l10n.plotHideAction(3)));
      await tester.tap(find.byTooltip(tester.l10n.plotRemoveAction(3)));

      expect(calls, ['cos(x)', 'visibility', 'removed']);
    });

    testWidgets('offers to show a hidden function', (tester) async {
      await pumpField(
        tester,
        PlotFunction(id: 0, text: 'x', colorIndex: 0, isVisible: false),
      );

      expect(find.byTooltip(tester.l10n.plotShowAction(3)), findsOneWidget);
      expect(find.byTooltip(tester.l10n.plotHideAction(3)), findsNothing);
    });

    testWidgets('shows the error only when the user is not typing', (
      tester,
    ) async {
      final error = find.text(tester.l10n.plotInvalidFunction);
      await pumpField(
        tester,
        PlotFunction(id: 0, text: 'sin(', colorIndex: 0),
      );
      expect(error, findsOneWidget);

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();

      expect(error, findsNothing);

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      expect(error, findsOneWidget);
    });

    testWidgets('explains an ambiguous comma', (tester) async {
      await pumpField(
        tester,
        PlotFunction(id: 0, text: '1,000x', colorIndex: 0),
      );

      expect(find.text(tester.l10n.ambiguousCommaError), findsOneWidget);
      expect(find.text(tester.l10n.plotInvalidFunction), findsNothing);
    });

    testWidgets('takes the focus only when it appears empty', (tester) async {
      await pumpField(tester, PlotFunction(id: 0, text: 'x', colorIndex: 0));
      expect(tester.testTextInput.hasAnyClients, isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await pumpField(tester, PlotFunction(id: 0, text: '', colorIndex: 0));

      expect(tester.testTextInput.hasAnyClients, isTrue);
      expect(find.text(tester.l10n.plotInvalidFunction), findsNothing);
    });

    testWidgets('takes the focus from the field in use', (tester) async {
      Future<void> pumpFields(List<PlotFunction> functions) async {
        await tester.pumpWidget(
          TestMaterialApp(
            child: FunctionList(
              functions: functions,
              onChanged: (_, _) {},
              onVisibilityToggled: (_) {},
              onRemoved: (_) {},
            ),
          ),
        );
        await tester.pump();
      }

      final first = PlotFunction(id: 0, text: 'x', colorIndex: 0);
      final second = PlotFunction(id: 1, text: '', colorIndex: 1);
      await pumpFields([first]);
      await tester.showKeyboard(find.byType(TextField));

      await pumpFields([first, second]);

      final fields = tester.widgetList<EditableText>(find.byType(EditableText));
      expect(fields.map((field) => field.focusNode.hasFocus), [false, true]);
    });
  });
}
