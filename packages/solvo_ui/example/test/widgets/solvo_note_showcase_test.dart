import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_note_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(body: SolvoNoteShowcase()),
      ),
    );
  }

  group('SolvoNoteShowcase', () {
    testWidgets('shows a note at the start and one in the middle', (
      tester,
    ) async {
      await pumpShowcase(tester);
      final notes = tester.widgetList<SolvoNote>(find.byType(SolvoNote));

      expect(notes.map((note) => note.textAlign), [null, TextAlign.center]);
    });
  });
}
