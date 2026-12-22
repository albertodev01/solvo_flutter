import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_text_field_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(body: SolvoTextFieldShowcase()),
      ),
    );
  }

  group('SolvoTextFieldShowcase', () {
    testWidgets('shows a normal, an invalid and a disabled field', (
      tester,
    ) async {
      await pumpShowcase(tester);

      expect(find.byType(SolvoTextField), findsNWidgets(3));
      expect(find.text('Check the expression'), findsOneWidget);
    });
  });
}
