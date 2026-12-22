import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/theme/solvo_colors.dart';
import 'package:solvo_ui/theme/solvo_theme.dart';
import 'package:solvo_ui/widgets/solvo_chip.dart';

void main() {
  const colors = SolvoColors.light();

  Future<void> pumpChip(WidgetTester tester, SolvoChip child) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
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
