import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/polynomials.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<EquationsGraph> pumpGraph(
    WidgetTester tester,
    PolynomialSolution? solution, {
    Size size = const Size(1100, 550),
  }) async {
    tester.setWindowSize(desktopSize);
    await tester.pumpWidget(
      TestMaterialApp(
        child: Center(
          child: SizedBox.fromSize(
            size: size,
            child: PolynomialGraph(
              equation: solution?.equationText ?? '',
              plot: solution?.plot,
            ),
          ),
        ),
      ),
    );
    return tester.widget(find.byType(EquationsGraph));
  }

  group('PolynomialGraph', () {
    testWidgets('is an empty plane without a plot', (tester) async {
      final graph = await pumpGraph(tester, null);

      expect(graph.functions, isEmpty);
      expect(graph.points, isEmpty);
      expect(
        find.bySemanticsLabel(tester.l10n.plotGraphLabel(0)),
        findsOneWidget,
      );
    });

    testWidgets('has the curve and the real roots', (tester) async {
      final graph = await pumpGraph(tester, solvePolynomial(longEquation));

      expect(graph.functions.single.evaluator(0), 24);
      expect(
        graph.points.map((point) => (point.position, point.label)),
        [
          (const Offset(-2, 0), 'x₁ = -2'),
          (const Offset(1, 0), 'x₂ = 1'),
          (const Offset(3, 0), 'x₃ = 3'),
        ],
      );
      expect(
        graph.points.map((point) => point.style).toSet(),
        {GraphPointStyle.outlined},
      );
    });

    testWidgets('describes the equation to screen readers', (tester) async {
      await pumpGraph(tester, solvePolynomial());

      expect(
        find.bySemanticsLabel('Graph of x³ - 2x² - 5x + 6 = 0'),
        findsOneWidget,
      );
    });

    testWidgets('shows the roots, the peaks and the valleys on every window', (
      tester,
    ) async {
      final solution = solvePolynomial(longEquation);
      final bounds = solution.plot!.bounds.toRect();

      for (final size in const [Size(1100, 550), Size(358, 300)]) {
        final graph = await pumpGraph(tester, solution, size: size);
        final visible = graph.controller!.value.visibleBounds(
          tester.getSize(find.byType(EquationsGraph)),
        );

        expect(visible.left, closeTo(bounds.left, 1e-6));
        expect(visible.right, closeTo(bounds.right, 1e-6));
        expect(visible.top, closeTo(bounds.top, 1e-6));
        expect(visible.bottom, closeTo(bounds.bottom, 1e-6));
      }
    });
  });
}
