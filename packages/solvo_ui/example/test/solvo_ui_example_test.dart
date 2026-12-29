import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/solvo_ui_example.dart';
import 'package:solvo_ui_example/src/widgets/solvo_tokens_showcase.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) {
    // Built at runtime because coverage doesn't track const constructors.
    // ignore: prefer_const_constructors
    return tester.pumpWidget(SolvoUiExample());
  }

  SolvoColors colorsOf(WidgetTester tester) {
    return tester.element(find.byType(TabBar)).colors;
  }

  group('SolvoUiExample', () {
    testWidgets('the toggle switches between light and dark', (tester) async {
      await pumpApp(tester);

      expect(colorsOf(tester), const SolvoColors.light());

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(colorsOf(tester), const SolvoColors.dark());

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(colorsOf(tester), const SolvoColors.light());
    });

    testWidgets('renders a MaterialApp with a TabBar', (tester) async {
      await pumpApp(tester);

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.byType(TabBarView), findsOneWidget);
    });

    testWidgets('displays every tab label', (tester) async {
      await pumpApp(tester);

      const labels = [
        'Tokens',
        'SolvoButton',
        'SolvoChip',
        'SolvoCompactTextField',
        'SolvoFeedback',
        'SolvoIcons',
        'SolvoLoadingIndicator',
        'SolvoMatrixFrame',
        'SolvoNote',
        'SolvoSectionCard',
        'SolvoSegmentedControl',
        'SolvoTextField',
        'SolvoToggle',
        'SolvoValueTile',
      ];

      for (final label in labels) {
        expect(find.text(label), findsOneWidget);
      }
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
