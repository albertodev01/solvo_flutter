import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_section_card_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(body: SolvoSectionCardShowcase()),
      ),
    );
  }

  group('SolvoSectionCardShowcase', () {
    testWidgets('shows a card with and without a trailing widget', (
      tester,
    ) async {
      await pumpShowcase(tester);

      expect(find.byType(SolvoSectionCard), findsNWidgets(2));
      expect(find.text('Action'), findsOneWidget);
    });
  });
}
