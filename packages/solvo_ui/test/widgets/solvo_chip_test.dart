import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_colors.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';
import 'package:solvo_ui/src/widgets/solvo_chip.dart';

void main() {
  const colors = SolvoColors.light();

  Future<void> pumpChip(
    WidgetTester tester,
    SolvoChip child, {
    SolvoTheme theme = const SolvoTheme(),
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme.toThemeData(),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  Color? background(WidgetTester tester) {
    final finder = find.descendant(
      of: find.byType(SolvoChip),
      matching: find.byType(Material),
    );
    return tester.widget<Material>(finder).color;
  }

  final dashes = find.byWidgetPredicate(
    (widget) {
      return widget is CustomPaint &&
          widget.foregroundPainter is DashedPillPainter;
    },
  );

  group('SolvoChip', () {
    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await pumpChip(
        tester,
        SolvoChip(label: 'Newton', onPressed: () => taps++),
      );

      await tester.tap(find.text('Newton'));

      expect(taps, 1);
    });

    testWidgets('is dark only when selected', (tester) async {
      await pumpChip(
        tester,
        SolvoChip(label: 'Newton', selected: true, onPressed: () {}),
      );

      expect(background(tester), colors.inverseSurface);

      await pumpChip(
        tester,
        SolvoChip(label: 'Newton', selected: false, onPressed: () {}),
      );

      expect(background(tester), colors.surfaceMuted);
      expect(dashes, findsNothing);
    });

    testWidgets('keeps its label readable while focused', (tester) async {
      for (final theme in const [SolvoTheme(), SolvoTheme.dark()]) {
        for (final selected in [true, false]) {
          await pumpChip(
            tester,
            SolvoChip(label: 'Newton', selected: selected, onPressed: () {}),
            theme: theme,
          );
          await tester.pumpAndSettle();

          final focusColor = tester
              .widget<InkWell>(find.byType(InkWell))
              .focusColor!;
          final fill = Color.alphaBlend(focusColor, background(tester)!);
          final label = tester.widget<Text>(find.text('Newton')).style!.color!;
          final luminances = [
            fill.computeLuminance() + 0.05,
            label.computeLuminance() + 0.05,
          ]..sort();

          expect(luminances.last / luminances.first, greaterThan(4.5));
        }
      }
    });

    testWidgets('has a dashed outline and no fill when disabled', (
      tester,
    ) async {
      await pumpChip(
        tester,
        const SolvoChip(label: 'Cholesky', selected: true, onPressed: null),
      );

      expect(background(tester), Colors.transparent);
      expect(dashes, findsOneWidget);
    });

    testWidgets('describes its state to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpChip(
        tester,
        SolvoChip(label: 'Newton', selected: true, onPressed: () {}),
      );

      expect(
        tester.getSemantics(find.byType(SolvoChip)),
        isSemantics(
          label: 'Newton',
          isButton: true,
          isEnabled: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );

      handle.dispose();
    });
  });

  group('DashedPillPainter', () {
    test('repaints only when the color changes', () {
      const painter = DashedPillPainter(color: Colors.red);

      expect(
        painter.shouldRepaint(const DashedPillPainter(color: Colors.red)),
        isFalse,
      );
      expect(
        painter.shouldRepaint(const DashedPillPainter(color: Colors.blue)),
        isTrue,
      );
    });
  });
}
