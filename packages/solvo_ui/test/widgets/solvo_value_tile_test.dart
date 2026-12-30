import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_colors.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';
import 'package:solvo_ui/src/widgets/solvo_value_tile.dart';

void main() {
  const colors = SolvoColors.light();

  Future<void> pumpTile(WidgetTester tester, Widget child) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  Color? background(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(SolvoValueTile),
        matching: find.byType(DecoratedBox),
      ),
    );

    return (box.decoration as BoxDecoration).color;
  }

  group('SolvoValueTile', () {
    testWidgets('shows the label and the value', (tester) async {
      await pumpTile(tester, const SolvoValueTile(label: 'Rank', value: '3'));

      expect(find.text('Rank'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('sets the value in the font size of its size', (tester) async {
      for (final size in SolvoValueTileSize.values) {
        await pumpTile(
          tester,
          SolvoValueTile(label: 'Rank', value: '3', size: size),
        );

        expect(
          tester.widget<Text>(find.text('3')).style?.fontSize,
          size.fontSize,
        );
      }
    });

    testWidgets('turns dark when highlighted', (tester) async {
      await pumpTile(tester, const SolvoValueTile(label: 'Root', value: '1'));

      expect(background(tester), colors.background);

      await pumpTile(
        tester,
        const SolvoValueTile(label: 'Root', value: '1', highlighted: true),
      );

      expect(background(tester), colors.inverseSurface);
      expect(
        tester.widget<Text>(find.text('1')).style?.color,
        colors.onInverseSurface,
      );
    });

    testWidgets('shrinks a value that is too long', (tester) async {
      const value = '-0.8660254037844387';
      await pumpTile(
        tester,
        const SizedBox(
          width: 120,
          child: SolvoValueTile(
            label: 'x₁',
            value: value,
            size: SolvoValueTileSize.large,
          ),
        ),
      );

      expect(
        tester.getRect(find.text(value)).width,
        closeTo(88, 0.01),
      );
    });

    testWidgets('is as tall with a shrunk value as with a short one', (
      tester,
    ) async {
      Future<double> heightOf(String value) async {
        await pumpTile(
          tester,
          SizedBox(
            width: 120,
            child: SolvoValueTile(label: 'x₁', value: value),
          ),
        );

        return tester.getSize(find.byType(SolvoValueTile)).height;
      }

      expect(
        await heightOf('-0.8660254037844387'),
        await heightOf('1'),
      );
    });

    testWidgets('is announced as a single item', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpTile(tester, const SolvoValueTile(label: 'Rank', value: '3'));

      expect(
        tester.getSemantics(find.byType(SolvoValueTile)),
        isSemantics(label: 'Rank\n3'),
      );

      handle.dispose();
    });
  });
}
