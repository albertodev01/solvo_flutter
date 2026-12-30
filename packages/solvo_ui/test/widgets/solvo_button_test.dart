import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_colors.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';
import 'package:solvo_ui/src/widgets/solvo_button.dart';

void main() {
  const colors = SolvoColors.light();

  Future<void> pumpButton(
    WidgetTester tester,
    SolvoButton button, {
    SolvoTheme theme = const SolvoTheme(),
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme.toThemeData(),
        home: Scaffold(body: Center(child: button)),
      ),
    );
  }

  Material buttonMaterial(WidgetTester tester) {
    return tester.widget<Material>(
      find.descendant(
        of: find.byType(FilledButton),
        matching: find.byType(Material),
      ),
    );
  }

  group('SolvoButton', () {
    testWidgets('shows the label and calls onPressed when tapped', (
      tester,
    ) async {
      var taps = 0;
      await pumpButton(
        tester,
        SolvoButton(label: 'Solve', onPressed: () => taps++),
      );

      await tester.tap(find.text('Solve'));

      expect(taps, 1);
    });

    testWidgets('shows the icon before the label', (tester) async {
      await pumpButton(
        tester,
        SolvoButton(label: 'Undo', icon: Icons.undo, onPressed: () {}),
      );

      expect(find.byIcon(Icons.undo), findsOneWidget);
    });

    group('color roles', () {
      final expectations = {
        SolvoButtonVariant.accent: (colors.accent, colors.onAccent),
        SolvoButtonVariant.primary: (colors.primary, colors.onPrimary),
        SolvoButtonVariant.secondary: (colors.surfaceMuted, colors.textPrimary),
        SolvoButtonVariant.outline: (Colors.transparent, colors.textPrimary),
      };

      for (final MapEntry(key: variant, value: (background, foreground))
          in expectations.entries) {
        testWidgets('${variant.name} uses its color roles', (tester) async {
          await pumpButton(
            tester,
            SolvoButton(label: 'Solve', variant: variant, onPressed: () {}),
          );
          final material = buttonMaterial(tester);

          expect(material.color, background);
          expect(material.textStyle?.color, foreground);
        });
      }
    });

    testWidgets('outline draws a border', (tester) async {
      await pumpButton(
        tester,
        SolvoButton(
          label: 'Give feedback',
          variant: SolvoButtonVariant.outline,
          onPressed: () {},
        ),
      );
      final shape = buttonMaterial(tester).shape;

      expect(
        shape,
        isA<RoundedRectangleBorder>().having(
          (border) => border.side.color,
          'side color',
          colors.border,
        ),
      );
    });

    testWidgets('looks disabled and ignores taps without onPressed', (
      tester,
    ) async {
      await pumpButton(
        tester,
        const SolvoButton(
          label: 'Disabled',
          variant: SolvoButtonVariant.accent,
          onPressed: null,
        ),
      );
      final material = buttonMaterial(tester);

      expect(material.color, colors.disabled);
      expect(material.textStyle?.color, colors.onDisabled);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
        isFalse,
      );
    });

    testWidgets('only enabled loud variants cast a shadow', (tester) async {
      Future<bool> hasShadow(SolvoButton button) async {
        await pumpButton(tester, button);
        final box = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byType(SolvoButton),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );

        return (box.decoration as BoxDecoration).boxShadow != null;
      }

      expect(
        await hasShadow(SolvoButton(label: 'a', onPressed: () {})),
        isTrue,
      );
      expect(
        await hasShadow(
          SolvoButton(
            label: 'b',
            variant: SolvoButtonVariant.secondary,
            onPressed: () {},
          ),
        ),
        isFalse,
      );
      expect(
        await hasShadow(const SolvoButton(label: 'c', onPressed: null)),
        isFalse,
      );
    });

    testWidgets('shrinks while held down and recovers on release', (
      tester,
    ) async {
      await pumpButton(tester, SolvoButton(label: 'Hold', onPressed: () {}));
      double scale() =>
          tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Hold')),
      );
      await tester.pump();

      expect(scale(), lessThan(1));

      await gesture.up();
      await tester.pump();

      expect(scale(), 1);
    });

    testWidgets('tints its shadow with the shadow role', (tester) async {
      for (final theme in const [SolvoTheme(), SolvoTheme.dark()]) {
        await pumpButton(
          tester,
          SolvoButton(label: 'a', onPressed: () {}),
          theme: theme,
        );
        await tester.pumpAndSettle();

        final finder = find.descendant(
          of: find.byType(SolvoButton),
          matching: find.byType(DecoratedBox),
        );
        final shadows = tester
            .widgetList<DecoratedBox>(finder)
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .expand((decoration) => decoration.boxShadow ?? <BoxShadow>[]);

        expect(
          shadows.single.color,
          theme.colors.shadow.withValues(alpha: 0.18),
        );
      }
    });
  });
}
