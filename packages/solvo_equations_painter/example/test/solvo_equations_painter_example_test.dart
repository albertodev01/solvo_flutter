import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_equations_painter_example/src/solvo_equations_painter_example.dart';
import 'package:solvo_equations_painter_example/src/widgets/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

void main() {
  // The equations panel has icon buttons too, so look only in the app bar.
  final themeButton = find.descendant(
    of: find.byType(AppBar),
    matching: find.byType(IconButton),
  );

  SolvoColors colorsOf(WidgetTester tester) {
    return tester.element(find.byType(EquationsGraph)).colors;
  }

  group('SolvoEquationsPainterExample', () {
    testWidgets('applies the light and dark Solvo themes', (tester) async {
      await tester.pumpWidget(
        const SolvoEquationsPainterExample(),
      );

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(
        app.theme?.extension<SolvoColors>(),
        const SolvoColors.light(),
      );
      expect(
        app.darkTheme?.extension<SolvoColors>(),
        const SolvoColors.dark(),
      );
    });

    testWidgets('opens on the equations page', (tester) async {
      await tester.pumpWidget(
        const SolvoEquationsPainterExample(),
      );

      expect(
        find.byType(EquationsPage),
        findsOneWidget,
      );
    });

    testWidgets('starts light and follows the theme button', (tester) async {
      await tester.pumpWidget(
        const SolvoEquationsPainterExample(),
      );

      expect(colorsOf(tester), const SolvoColors.light());

      await tester.tap(themeButton);
      await tester.pumpAndSettle();

      expect(colorsOf(tester), const SolvoColors.dark());

      await tester.tap(themeButton);
      await tester.pumpAndSettle();

      expect(colorsOf(tester), const SolvoColors.light());
    });

    testWidgets('keeps the plotted equations when the theme changes', (
      tester,
    ) async {
      await tester.pumpWidget(
        const SolvoEquationsPainterExample(),
      );
      List<GraphFunction> plotted() =>
          tester.widget<EquationsGraph>(find.byType(EquationsGraph)).functions;

      await tester.tap(find.byTooltip('Remove cos(x)'));
      await tester.pump();
      final functions = plotted();

      await tester.tap(themeButton);
      await tester.pumpAndSettle();

      expect(functions, hasLength(1));
      expect(plotted(), functions);
    });
  });
}
