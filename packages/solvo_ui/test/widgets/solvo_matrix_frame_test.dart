import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_colors.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';
import 'package:solvo_ui/src/tokens/solvo_palette.dart';
import 'package:solvo_ui/src/widgets/solvo_matrix_frame.dart';

void main() {
  Future<void> pumpFrame(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(
          body: Center(
            child: SolvoMatrixFrame(
              child: SizedBox(width: 100, height: 60),
            ),
          ),
        ),
      ),
    );
  }

  group('SolvoMatrixFrame', () {
    testWidgets('adds the space for the brackets around the child', (
      tester,
    ) async {
      await pumpFrame(tester);

      expect(
        tester.getSize(find.byType(SolvoMatrixFrame)),
        SolvoMatrixFrame.padding.inflateSize(const Size(100, 60)),
      );
    });

    testWidgets('paints one bracket on each side', (tester) async {
      await pumpFrame(tester);
      final color = const SolvoColors.light().textHeading;

      expect(
        find.byType(SolvoMatrixFrame),
        paints
          ..path(
            color: color,
            style: PaintingStyle.stroke,
            includes: const [Offset(2, 38)],
            excludes: const [Offset(122, 38)],
          )
          ..path(
            color: color,
            style: PaintingStyle.stroke,
            includes: const [Offset(122, 38)],
            excludes: const [Offset(2, 38)],
          ),
      );
    });
  });

  group('BracketsPainter', () {
    test('repaints only for another color', () {
      const painter = BracketsPainter(color: SolvoPalette.white);

      expect(
        painter.shouldRepaint(const BracketsPainter(color: SolvoPalette.white)),
        isFalse,
      );
      expect(
        painter.shouldRepaint(const BracketsPainter(color: SolvoPalette.ink)),
        isTrue,
      );
    });
  });
}
