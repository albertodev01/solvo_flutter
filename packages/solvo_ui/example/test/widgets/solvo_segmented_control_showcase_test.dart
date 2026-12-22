import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_segmented_control_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(body: SolvoSegmentedControlShowcase()),
      ),
    );
  }

  group('SolvoSegmentedControlShowcase', () {
    testWidgets('changes every control when a segment is tapped', (
      tester,
    ) async {
      await pumpShowcase(tester);

      await tester.tap(find.text('Midpoint').first);
      await tester.pumpAndSettle();

      final controls = tester.widgetList<SolvoSegmentedControl<int>>(
        find.byType(SolvoSegmentedControl<int>),
      );

      expect(controls.map((control) => control.selected), [1, 1, 1]);
    });
  });
}
