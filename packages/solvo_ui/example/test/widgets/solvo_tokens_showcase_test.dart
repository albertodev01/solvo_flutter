import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_tokens_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: SolvoTokensShowcase(),
          ),
        ),
      ),
    );
  }

  group('SolvoTokensShowcase', () {
    testWidgets('renders the raw palette section', (tester) async {
      await pumpShowcase(tester);

      expect(find.text('Raw palette'), findsOneWidget);
    });

    testWidgets('renders the semantic roles section', (tester) async {
      await pumpShowcase(tester);

      expect(find.text('Semantic roles'), findsOneWidget);
    });

    testWidgets('renders the typography section', (tester) async {
      await pumpShowcase(tester);

      expect(find.text('Nunito, text theme'), findsOneWidget);
    });

    testWidgets('renders the spacing, radius and motion section', (
      tester,
    ) async {
      await pumpShowcase(tester);

      expect(find.text('Spacing, radius and motion'), findsOneWidget);
    });

    testWidgets('renders palette group labels', (tester) async {
      await pumpShowcase(tester);

      expect(
        find.text('SAND · BACKGROUNDS'),
        findsOneWidget,
      );
      expect(
        find.text('STONE · SURFACES AND TEXT'),
        findsOneWidget,
      );
    });

    testWidgets('renders radius label', (tester) async {
      await pumpShowcase(tester);

      expect(find.text('RADIUS · SOLVORADIUS'), findsOneWidget);
    });

    testWidgets('renders durations label', (tester) async {
      await pumpShowcase(tester);

      expect(find.text('DURATIONS · SOLVODURATIONS'), findsOneWidget);
    });
  });
}
