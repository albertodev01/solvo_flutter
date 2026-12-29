import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/systems.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  const colors = SolvoColors.light();

  Future<FittedGraph> pumpGraph(
    WidgetTester tester,
    List<List<String>> rows,
  ) async {
    await tester.pumpWidget(
      TestMaterialApp(
        child: SizedBox(
          height: 400,
          child: SystemGraph(plot: solveSystem(rows: rows).plot!),
        ),
      ),
    );

    return tester.widget(find.byType(FittedGraph));
  }

  group('SystemGraph', () {
    test('can show every solution that has a plot', () {
      expect(
        maxPlotCoordinate,
        lessThanOrEqualTo(GraphViewport.maxCoordinate),
      );
    });

    testWidgets('has a line for each equation and the solution', (
      tester,
    ) async {
      final graph = await pumpGraph(tester, const [
        ['2', '1', '5'],
        ['1', '-1', '1'],
      ]);

      expect(graph.functions.map((function) => function.color), [
        colors.accent,
        colors.onSuccessContainer,
      ]);
      expect(graph.functions.map((function) => function.evaluator(0)), [5, -1]);
      expect(graph.points.single.x, 2);
      expect(graph.points.single.y, 1);
      expect(graph.points.single.label, 'x₁ = 2, x₂ = 1');
      expect(graph.guides.map((guide) => (guide.end, guide.isDashed)), [
        (const Offset(2, 0), true),
        (const Offset(0, 1), true),
      ]);
    });

    testWidgets('draws vertical lines as solid guides', (tester) async {
      final graph = await pumpGraph(tester, const [
        ['2', '0', '6'],
        ['1', '-1', '1'],
      ]);

      expect(graph.functions.single.color, colors.onSuccessContainer);
      final line = graph.guides.last;
      expect(line.isDashed, isFalse);
      expect(line.color, colors.accent);
      expect((line.start.dx, line.end.dx), (3, 3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('has the equations in the legend and in the label', (
      tester,
    ) async {
      final graph = await pumpGraph(tester, const [
        ['2', '1', '5'],
        ['1', '-1', '1'],
      ]);

      expect(find.text('2x₁ + x₂ = 5'), findsOneWidget);
      expect(find.text('x₁ - x₂ = 1'), findsOneWidget);
      expect(
        graph.semanticsLabel,
        tester.l10n.systemGraphLabel('2x₁ + x₂ = 5', 'x₁ - x₂ = 1'),
      );
    });
  });
}
