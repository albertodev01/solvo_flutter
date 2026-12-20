import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_feedback_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(
          body: SingleChildScrollView(child: SolvoFeedbackShowcase()),
        ),
      ),
    );
  }

  group('SolvoFeedbackShowcase', () {
    testWidgets('renders all three feedback variants', (tester) async {
      await pumpShowcase(tester);

      expect(find.byType(SolvoFeedback), findsNWidgets(3));
    });

    testWidgets('shows success banner text', (tester) async {
      await pumpShowcase(tester);

      expect(find.text('Success'), findsOneWidget);
      expect(find.text('All is good'), findsOneWidget);
    });

    testWidgets('shows warning banner text', (tester) async {
      await pumpShowcase(tester);

      expect(find.text('Warning'), findsOneWidget);
      expect(find.text('Something is not quite ok'), findsOneWidget);
    });

    testWidgets('shows error banner text', (tester) async {
      await pumpShowcase(tester);

      expect(find.text('Error'), findsOneWidget);
      expect(find.text('There is something wrong'), findsOneWidget);
    });
  });
}
