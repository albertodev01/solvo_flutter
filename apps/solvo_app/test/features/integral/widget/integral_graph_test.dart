import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/integrals.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpGraph(
    WidgetTester tester,
    IntegralSolution? solution, {
    Size size = const Size(600, 400),
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: Center(
          child: SizedBox.fromSize(
            size: size,
            child: IntegralGraph(solution: solution),
          ),
        ),
      ),
    );
  }

  EquationsGraph graph(WidgetTester tester) {
    return tester.widget(find.byType(EquationsGraph));
  }

  GraphViewport viewport(WidgetTester tester) {
    return graph(tester).controller!.value;
  }

  Rect visible(WidgetTester tester) {
    return viewport(
      tester,
    ).visibleBounds(tester.getSize(find.byType(EquationsGraph)));
  }

  group('IntegralGraph', () {
    testWidgets('is an empty plane without an integral', (tester) async {
      await pumpGraph(tester, null);

      expect(graph(tester).functions, isEmpty);
      expect(graph(tester).points, isEmpty);
      expect(
        find.bySemanticsLabel(tester.l10n.plotGraphLabel(0)),
        findsOneWidget,
      );
    });

    testWidgets('colors the area between the bounds', (tester) async {
      await pumpGraph(tester, solveIntegral());
      final function = graph(tester).functions.single;

      expect(function.evaluator(math.pi / 2), closeTo(math.pi / 2, 1e-9));
      expect(function.showArea, isTrue);
      expect((function.areaStart, function.areaEnd), (0, math.pi));
      expect(
        find.bySemanticsLabel(tester.l10n.integralGraphLabel('x·sin(x)')),
        findsOneWidget,
      );
    });

    testWidgets('marks the bounds, even when they are swapped', (tester) async {
      await pumpGraph(tester, solveIntegral(lower: 'pi', upper: '0'));
      final function = graph(tester).functions.single;

      expect((function.areaStart, function.areaEnd), (0, math.pi));
      expect(
        graph(tester).points.map((point) => (point.x, point.label)),
        [(math.pi, 'a = π'), (0, 'b = 0')],
      );
    });

    testWidgets('shows the whole area', (tester) async {
      final solution = solveIntegral();

      for (final size in const [
        Size(1100, 320),
        Size(690, 460),
        Size(358, 300),
      ]) {
        await pumpGraph(tester, solution, size: size);

        final view = visible(tester);
        expect(view.left, lessThan(0));
        expect(view.right, greaterThan(math.pi));
        expect(view.top, lessThan(0));
        expect(view.bottom, greaterThan(solution.bounds.top));
      }
    });

    testWidgets('keeps the interval readable below a tall curve', (
      tester,
    ) async {
      await pumpGraph(
        tester,
        solveIntegral(function: 'x^3', upper: '10'),
      );
      expect(visible(tester).width, lessThan(80));
      expect(visible(tester).top, lessThan(0));
      expect(visible(tester).bottom, greaterThan(-visible(tester).top));

      await pumpGraph(
        tester,
        solveIntegral(function: '-x^3', upper: '10'),
      );
      expect(visible(tester).bottom, greaterThan(0));
      expect(visible(tester).bottom, lessThan(-visible(tester).top));
    });

    testWidgets('survives extreme intervals', (tester) async {
      await pumpGraph(tester, solveIntegral(function: '0', upper: '0'));
      expect(tester.takeException(), isNull);

      await pumpGraph(tester, solveIntegral(function: 'x', upper: '1e5'));
      expect(visible(tester).left, lessThan(0));
      expect(visible(tester).right, greaterThan(1e5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('has the default view without space', (tester) async {
      await pumpGraph(tester, solveIntegral(), size: Size.zero);

      expect(viewport(tester), const GraphViewport());
    });

    testWidgets('keeps the view when only the intervals change', (
      tester,
    ) async {
      await pumpGraph(tester, solveIntegral());
      graph(tester).controller!.zoomIn();
      final moved = viewport(tester);

      await pumpGraph(tester, solveIntegral(intervals: 8));
      expect(viewport(tester), moved);

      await pumpGraph(tester, solveIntegral(upper: '1'));
      expect(viewport(tester), isNot(moved));
    });

    testWidgets('fits the area again when the size changes', (tester) async {
      await pumpGraph(tester, solveIntegral());
      final before = viewport(tester);

      await pumpGraph(tester, solveIntegral(), size: const Size(300, 400));
      expect(viewport(tester), isNot(before));
    });

    testWidgets('resets to the area', (tester) async {
      await pumpGraph(tester, solveIntegral());
      final before = viewport(tester);

      await tester.tap(find.byTooltip(tester.l10n.graphZoomInAction));
      expect(viewport(tester), isNot(before));

      await tester.tap(find.byTooltip(tester.l10n.graphResetAction));
      expect(viewport(tester), before);
    });
  });
}
