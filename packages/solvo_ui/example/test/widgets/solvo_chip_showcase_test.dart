import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_chip_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(body: SolvoChipShowcase()),
      ),
    );
  }

  group('SolvoChipShowcase', () {
    testWidgets('selects the tapped chip', (tester) async {
      bool? isSelected(String label) {
        return tester
            .widget<SolvoChip>(find.widgetWithText(SolvoChip, label))
            .selected;
      }

      await pumpShowcase(tester);

      expect(isSelected('Newton'), isTrue);

      await tester.tap(find.text('Brent'));
      await tester.pump();

      expect(isSelected('Newton'), isFalse);
      expect(isSelected('Brent'), isTrue);
    });

    testWidgets('shows a disabled chip', (tester) async {
      await pumpShowcase(tester);
      final chip = tester.widget<SolvoChip>(
        find.widgetWithText(SolvoChip, 'Unavailable'),
      );

      expect(chip.onPressed, isNull);
    });
  });
}
