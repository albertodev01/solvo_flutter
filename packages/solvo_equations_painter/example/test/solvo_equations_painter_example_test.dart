import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter_example/src/solvo_equations_painter_example.dart';
import 'package:solvo_equations_painter_example/src/widgets/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

void main() {
  group('SolvoEquationsPainterExample', () {
    testWidgets('applies the Solvo theme', (tester) async {
      await tester.pumpWidget(
        const SolvoEquationsPainterExample(),
      );

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(
        app.theme?.extension<SolvoColors>(),
        const SolvoColors.light(),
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
  });
}
