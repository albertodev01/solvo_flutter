import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_equations_painter_example/src/solvo_equations_painter_example.dart';
import 'package:solvo_equations_painter_example/src/widgets/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

void main() {
  final themeButton = find.byTooltip('Switch theme');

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
      GraphFunction plotted() => tester
          .widget<EquationsGraph>(find.byType(EquationsGraph))
          .functions
          .single;

      await tester.tap(find.text('Equations (2)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove cos(x)'));
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      final function = plotted();

      await tester.tap(themeButton);
      await tester.pumpAndSettle();

      expect(function.color, const SolvoColors.light().accent);
      expect(plotted().evaluator, function.evaluator);
      expect(plotted().color, const SolvoColors.dark().accent);
    });
  });
}
