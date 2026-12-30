// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';
import 'package:solvo_ui/src/widgets/widgets.dart';

void main() {
  Future<Text> pumpNote(WidgetTester tester, SolvoNote note) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: Scaffold(body: note),
      ),
    );
    return tester.widget(find.text(note.text));
  }

  group('SolvoNote', () {
    testWidgets('is at the start by default', (tester) async {
      final text = await pumpNote(tester, SolvoNote('A note'));
      final theme = const SolvoTheme().toThemeData().textTheme.bodyMedium;

      expect(text.textAlign, isNull);
      expect(text.style?.fontSize, theme?.fontSize);
      expect(text.style?.fontWeight, FontWeight.w600);
    });

    testWidgets('can be in the middle', (tester) async {
      final text = await pumpNote(
        tester,
        const SolvoNote('A note', textAlign: TextAlign.center),
      );

      expect(text.textAlign, TextAlign.center);
    });
  });
}
