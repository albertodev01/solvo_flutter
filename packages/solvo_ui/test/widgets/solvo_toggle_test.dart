import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/theme/solvo_colors.dart';
import 'package:solvo_ui/theme/solvo_theme.dart';
import 'package:solvo_ui/widgets/solvo_toggle.dart';

void main() {
  const colors = SolvoColors.light();

  Future<void> pumpToggle(
    WidgetTester tester,
    SolvoToggle toggle, {
    SolvoTheme theme = const SolvoTheme(),
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme.toThemeData(),
        home: Scaffold(body: Center(child: toggle)),
      ),
    );
  }

  BoxDecoration track(WidgetTester tester) {
    final widget = tester
        .widget<AnimatedContainer>(find.byType(AnimatedContainer))
        .decoration!;
    return widget as BoxDecoration;
  }

  group('SolvoToggle', () {
    testWidgets('reports the flipped value when tapped', (tester) async {
      final changes = <bool>[];
      await pumpToggle(
        tester,
        SolvoToggle(value: false, onChanged: changes.add),
      );

      await tester.tap(find.byType(SolvoToggle));

      expect(changes, [true]);
    });

    testWidgets('fades out and survives taps when onChanged is null', (
      tester,
    ) async {
      await pumpToggle(
        tester,
        const SolvoToggle(value: true, onChanged: null),
      );

      await tester.tap(find.byType(SolvoToggle));

      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        0.5,
      );
    });

    testWidgets('fills the track with the accent when on', (tester) async {
      await pumpToggle(tester, SolvoToggle(value: true, onChanged: (_) {}));

      expect(track(tester).color, colors.accent);
      expect(
        tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).alignment,
        Alignment.centerRight,
      );
    });

    testWidgets('uses the border color when off', (tester) async {
      await pumpToggle(tester, SolvoToggle(value: false, onChanged: (_) {}));

      expect(track(tester).color, colors.border);
      expect(
        tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).alignment,
        Alignment.centerLeft,
      );
    });

    testWidgets('flips with the keyboard once focused', (tester) async {
      final changes = <bool>[];
      await pumpToggle(
        tester,
        SolvoToggle(value: false, onChanged: changes.add),
      );

      Focus.of(tester.element(find.byType(GestureDetector))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);

      expect(changes, [true]);
    });

    testWidgets('shows a focus ring when focused via keyboard', (tester) async {
      await pumpToggle(tester, SolvoToggle(value: false, onChanged: (_) {}));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(track(tester).boxShadow, isNotEmpty);
      expect(track(tester).boxShadow!.first.color, colors.accentMuted);
    });

    testWidgets('describes its state to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpToggle(
        tester,
        SolvoToggle(
          value: true,
          onChanged: (_) {},
          semanticsLabel: 'Sound effects',
        ),
      );

      expect(
        tester.getSemantics(find.byType(SolvoToggle)),
        isSemantics(
          label: 'Sound effects',
          hasToggledState: true,
          isToggled: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );

      handle.dispose();
    });

    testWidgets('tints its shadow with the shadow role', (tester) async {
      for (final theme in const [SolvoTheme(), SolvoTheme.dark()]) {
        await pumpToggle(
          tester,
          SolvoToggle(value: true, onChanged: (_) {}),
          theme: theme,
        );
        await tester.pumpAndSettle();

        final finder = find.descendant(
          of: find.byType(SolvoToggle),
          matching: find.byType(DecoratedBox),
        );
        final shadows = tester
            .widgetList<DecoratedBox>(finder)
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .expand((decoration) => decoration.boxShadow ?? <BoxShadow>[]);

        expect(
          shadows.single.color,
          theme.colors.shadow.withValues(alpha: 0.3),
        );
      }
    });
  });
}
