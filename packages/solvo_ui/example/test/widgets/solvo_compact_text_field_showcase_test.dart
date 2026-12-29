import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_compact_text_field_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(body: SolvoCompactTextFieldShowcase()),
      ),
    );
  }

  group('SolvoCompactTextFieldShowcase', () {
    List<String> textsOf(WidgetTester tester) {
      return tester
          .widgetList<SolvoCompactTextField>(find.byType(SolvoCompactTextField))
          .map((field) => field.text)
          .toList();
    }

    testWidgets('shows values of every length and an error', (tester) async {
      await pumpShowcase(tester);

      expect(textsOf(tester), ['1', '-1.5+2i', '1.25+3.75i', '', '2+']);
    });

    testWidgets('can be edited and cleared', (tester) async {
      await pumpShowcase(tester);

      await tester.enterText(find.byType(TextField).at(3), '7');
      await tester.pump();
      expect(textsOf(tester)[3], '7');

      await tester.tap(find.text('Clear'));
      await tester.pump();
      expect(textsOf(tester), ['', '', '', '', '2+']);
      expect(find.text('7'), findsNothing);
    });
  });
}
