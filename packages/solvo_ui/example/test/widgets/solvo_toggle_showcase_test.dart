import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_toggle_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(body: SolvoToggleShowcase()),
      ),
    );
  }

  group('SolvoToggleShowcase', () {
    testWidgets('renders a toggle with a label and one with icons', (
      tester,
    ) async {
      await pumpShowcase(tester);

      expect(find.byType(SolvoToggle), findsNWidgets(2));
      expect(find.text('Sound effects'), findsOneWidget);
      expect(find.byIcon(Icons.light_mode), findsOneWidget);
      expect(find.byIcon(Icons.dark_mode), findsOneWidget);
    });

    testWidgets('toggle starts enabled (on)', (tester) async {
      await pumpShowcase(tester);

      final toggle = tester.widget<SolvoToggle>(
        find.byType(SolvoToggle).first,
      );

      expect(toggle.value, isTrue);
    });

    testWidgets('tapping the toggle flips its value', (tester) async {
      await pumpShowcase(tester);

      await tester.tap(find.byType(SolvoToggle).first);
      await tester.pumpAndSettle();

      final toggle = tester.widget<SolvoToggle>(
        find.byType(SolvoToggle).first,
      );

      expect(toggle.value, isFalse);
    });

    testWidgets('tapping twice returns to the original state', (tester) async {
      await pumpShowcase(tester);

      await tester.tap(find.byType(SolvoToggle).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(SolvoToggle).first);
      await tester.pumpAndSettle();

      final toggle = tester.widget<SolvoToggle>(
        find.byType(SolvoToggle).first,
      );

      expect(toggle.value, isTrue);
    });

    testWidgets('the toggle with icons flips on its own', (tester) async {
      await pumpShowcase(tester);

      await tester.tap(find.byType(SolvoToggle).last);
      await tester.pumpAndSettle();

      final values = tester
          .widgetList<SolvoToggle>(find.byType(SolvoToggle))
          .map((toggle) => toggle.value);
      expect(values, [true, true]);
    });
  });
}
