import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_button_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(body: SolvoButtonShowcase()),
      ),
    );
  }

  group('SolvoButtonShowcase', () {
    testWidgets('renders all five buttons', (tester) async {
      await pumpShowcase(tester);

      expect(find.byType(SolvoButton), findsNWidgets(5));
      expect(find.text('Primary'), findsOneWidget);
      expect(find.text('Accent'), findsOneWidget);
      expect(find.text('Secondary'), findsOneWidget);
      expect(find.text('Outline'), findsOneWidget);
      expect(find.text('Disabled'), findsOneWidget);
    });

    testWidgets('enabled buttons respond to taps', (tester) async {
      await pumpShowcase(tester);

      await tester.tap(find.text('Primary'));
      await tester.tap(find.text('Accent'));
      await tester.tap(find.text('Secondary'));
      await tester.tap(find.text('Outline'));
    });

    testWidgets('last button is disabled', (tester) async {
      await pumpShowcase(tester);

      final buttons = tester.widgetList<SolvoButton>(
        find.byType(SolvoButton),
      );
      final disabled = buttons.last;

      expect(disabled.onPressed, isNull);
    });
  });
}
