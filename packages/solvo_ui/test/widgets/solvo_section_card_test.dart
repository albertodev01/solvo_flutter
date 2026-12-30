import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';
import 'package:solvo_ui/src/widgets/solvo_section_card.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, Widget child) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  group('SolvoSectionCard', () {
    testWidgets('shows the title, the trailing widget and the child', (
      tester,
    ) async {
      await pumpCard(
        tester,
        const SolvoSectionCard(
          title: 'Solutions',
          trailing: Text('trailing'),
          child: Text('child'),
        ),
      );

      expect(find.text('Solutions'), findsOneWidget);
      expect(find.text('trailing'), findsOneWidget);
      expect(find.text('child'), findsOneWidget);
    });

    testWidgets('has no title line without a title and trailing widget', (
      tester,
    ) async {
      await pumpCard(tester, const SolvoSectionCard(child: Text('child')));

      expect(find.byType(Wrap), findsNothing);
    });

    testWidgets('moves the trailing widget below when space is short', (
      tester,
    ) async {
      Future<bool> isBelow(double width) async {
        await pumpCard(
          tester,
          SizedBox(
            width: width,
            child: const SolvoSectionCard(
              title: 'Title',
              trailing: SizedBox(key: Key('trailing'), width: 200, height: 20),
              child: Text('child'),
            ),
          ),
        );

        return tester.getTopLeft(find.byKey(const Key('trailing'))).dy >=
            tester.getBottomLeft(find.text('Title')).dy;
      }

      expect(await isBelow(600), isFalse);
      expect(await isBelow(260), isTrue);
    });

    testWidgets('lets the child fill a card with a fixed height', (
      tester,
    ) async {
      await pumpCard(
        tester,
        const SizedBox(
          height: 300,
          child: SolvoSectionCard(
            child: SizedBox.expand(key: Key('child')),
          ),
        ),
      );

      expect(
        tester.getSize(find.byKey(const Key('child'))).height,
        260,
      );
    });

    testWidgets('works where the height is unbounded', (tester) async {
      await pumpCard(
        tester,
        ListView(
          children: const [
            SolvoSectionCard(title: 'Title', child: Text('child')),
          ],
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('announces the title as a heading', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCard(
        tester,
        const SolvoSectionCard(title: 'Solutions', child: Text('child')),
      );

      expect(
        tester.getSemantics(find.text('Solutions')),
        isSemantics(label: 'Solutions', isHeader: true),
      );

      handle.dispose();
    });
  });
}
