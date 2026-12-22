import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_icons_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(body: SolvoIconsShowcase()),
      ),
    );
  }

  group('SolvoIconsShowcase', () {
    testWidgets('shows every icon with its name', (tester) async {
      await pumpShowcase(tester);

      for (final icon in SolvoIcons.values) {
        expect(find.text(icon.name), findsOneWidget);
      }
    });
  });
}
