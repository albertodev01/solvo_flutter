import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_loading_indicator_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(body: SolvoLoadingIndicatorShowcase()),
      ),
    );
  }

  group('SolvoLoadingIndicatorShowcase', () {
    testWidgets('renders a SolvoLoadingIndicator', (tester) async {
      await pumpShowcase(tester);

      expect(find.byType(SolvoLoadingIndicator), findsOneWidget);
    });

    testWidgets('indicator is centered', (tester) async {
      await pumpShowcase(tester);

      expect(find.byType(Center), findsOneWidget);
    });
  });
}
