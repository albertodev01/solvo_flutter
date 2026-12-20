// For testing without a const constructor the painter
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/theme/solvo_colors.dart';
import 'package:solvo_ui/theme/solvo_theme.dart';
import 'package:solvo_ui/widgets/solvo_loading_indicator.dart';

void main() {
  const colors = SolvoColors.light();

  Future<void> pumpIndicator(
    WidgetTester tester,
    SolvoLoadingIndicator indicator, {
    bool disableAnimations = false,
    SolvoTheme theme = const SolvoTheme(),
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme.toThemeData(),
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: Center(child: indicator),
        ),
      ),
    );
  }

  double turns(WidgetTester tester) {
    return tester
        .widget<RotationTransition>(
          find.byType(RotationTransition),
        )
        .turns
        .value;
  }

  RenderObject ring(WidgetTester tester) {
    return tester.renderObject(
      find.descendant(
        of: find.byType(SolvoLoadingIndicator),
        matching: find.byType(CustomPaint),
      ),
    );
  }

  group('SolvoLoadingIndicator', () {
    test('RingPainter', () {
      expect(
        RingPainter(
          trackColor: Colors.black,
          arcColor: Colors.black,
          strokeWidth: 1,
        ).shouldRepaint(
          RingPainter(
            trackColor: Colors.black,
            arcColor: Colors.black,
            strokeWidth: 1,
          ),
        ),
        isFalse,
      );
      expect(
        RingPainter(
          trackColor: Colors.black,
          arcColor: Colors.black,
          strokeWidth: 1,
        ).shouldRepaint(
          RingPainter(
            trackColor: Colors.black,
            arcColor: Colors.black,
            strokeWidth: 2,
          ),
        ),
        isTrue,
      );
      expect(
        RingPainter(
          trackColor: Colors.black,
          arcColor: Colors.black,
          strokeWidth: 1,
        ).shouldRepaint(
          RingPainter(
            trackColor: Colors.black,
            arcColor: Colors.orange,
            strokeWidth: 1,
          ),
        ),
        isTrue,
      );
      expect(
        RingPainter(
          trackColor: Colors.black,
          arcColor: Colors.black,
          strokeWidth: 1,
        ).shouldRepaint(
          RingPainter(
            trackColor: Colors.white,
            arcColor: Colors.black,
            strokeWidth: 1,
          ),
        ),
        isTrue,
      );
    });

    testWidgets('is 40 pixels wide by default', (tester) async {
      await pumpIndicator(tester, const SolvoLoadingIndicator());

      expect(
        tester.getSize(find.byType(SolvoLoadingIndicator)),
        const Size.square(40),
      );
    });

    testWidgets('spins over time', (tester) async {
      await pumpIndicator(tester, const SolvoLoadingIndicator());
      final start = turns(tester);

      await tester.pump(const Duration(milliseconds: 200));

      expect(turns(tester), isNot(start));
    });

    testWidgets('stays still when animations are disabled', (tester) async {
      await pumpIndicator(
        tester,
        const SolvoLoadingIndicator(),
        disableAnimations: true,
      );
      final start = turns(tester);

      await tester.pump(const Duration(milliseconds: 200));

      expect(turns(tester), start);
    });

    testWidgets('draws the track and an accent arc', (tester) async {
      await pumpIndicator(tester, const SolvoLoadingIndicator());

      expect(
        ring(tester),
        paints
          ..circle(color: colors.surfaceMuted)
          ..arc(color: colors.accent),
      );
    });

    testWidgets('uses a custom arc color', (tester) async {
      await pumpIndicator(
        tester,
        SolvoLoadingIndicator(color: colors.primary),
      );

      expect(ring(tester), paints..arc(color: colors.primary));
    });

    testWidgets('exposes its label to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpIndicator(
        tester,
        const SolvoLoadingIndicator(semanticsLabel: 'Loading level'),
      );

      expect(find.bySemanticsLabel('Loading level'), findsOneWidget);

      handle.dispose();
    });

    testWidgets('repaints when the size changes', (tester) async {
      await pumpIndicator(tester, const SolvoLoadingIndicator());
      await pumpIndicator(tester, const SolvoLoadingIndicator(size: 60));

      expect(
        tester.getSize(find.byType(SolvoLoadingIndicator)),
        const Size.square(60),
      );
    });
  });
}
