import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui_example/src/solvo_ui_example.dart';
import 'package:solvo_ui_example/src/widgets/solvo_tokens_showcase.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) {
    return tester.pumpWidget(const SolvoUiExample());
  }

  group('SolvoUiExample', () {
    testWidgets('renders a MaterialApp with a TabBar', (tester) async {
      await pumpApp(tester);

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.byType(TabBarView), findsOneWidget);
    });

    testWidgets('displays all five tab labels', (tester) async {
      await pumpApp(tester);

      expect(find.text('Tokens'), findsOneWidget);
      expect(find.text('SolvoButton'), findsOneWidget);
      expect(find.text('SolvoFeedback'), findsOneWidget);
      expect(find.text('SolvoLoadingIndicator'), findsOneWidget);
      expect(find.text('SolvoToggle'), findsOneWidget);
    });

    testWidgets('first tab (Tokens) is shown by default', (tester) async {
      await pumpApp(tester);

      expect(find.byType(SolvoTokensShowcase), findsOneWidget);
    });

    testWidgets('tapping a tab switches the visible content', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.text('SolvoButton'));
      await tester.pumpAndSettle();

      expect(find.byType(SolvoTokensShowcase), findsNothing);
    });
  });
}
