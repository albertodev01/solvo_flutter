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

      expect(find.text('Progress saved'), findsOneWidget);
      expect(
        find.text('Your best score of 732 is stored on this device.'),
        findsOneWidget,
      );
    });

    testWidgets('shows warning banner text', (tester) async {
      await pumpShowcase(tester);

      expect(find.text('One life left'), findsOneWidget);
      expect(
        find.text('Hit another wall and the run ends.'),
        findsOneWidget,
      );
    });

    testWidgets('shows error banner text', (tester) async {
      await pumpShowcase(tester);

      expect(find.text("Couldn't load the leaderboard"), findsOneWidget);
      expect(
        find.text('Check your connection, then pull down to try again.'),
        findsOneWidget,
      );
    });
  });
}
