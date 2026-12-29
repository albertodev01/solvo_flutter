import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/graph.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/nonlinear.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<EquationsGraph> pumpGraph(
    WidgetTester tester,
    NonlinearSolution? solution, {
    Size size = const Size(1100, 320),
  }) async {
    tester.setWindowSize(desktopSize);
    await tester.pumpWidget(
      TestMaterialApp(
        child: Center(
          child: SizedBox.fromSize(
            size: size,
            child: NonlinearGraph(solution: solution),
          ),
        ),
      ),
    );
    return tester.widget(find.byType(EquationsGraph));
  }

  List<(Offset, Offset)> segmentsOf(EquationsGraph graph) {
    return graph.guides.map((guide) => (guide.start, guide.end)).toList();
  }

  group('NonlinearGraph', () {
    testWidgets('is an empty plane without a solution', (tester) async {
      final graph = await pumpGraph(tester, null);

      expect(graph.functions, isEmpty);
      expect(graph.points, isEmpty);
      expect(graph.guides, isEmpty);
      expect(
        find.bySemanticsLabel(tester.l10n.plotGraphLabel(0)),
        findsOneWidget,
      );
    });

    testWidgets('marks the start and the root', (tester) async {
      final graph = await pumpGraph(tester, solveEquation());

      expect(graph.functions.single.evaluator(0), 1);
      expect(
        graph.points.map((point) => (point.label, point.style)),
        [
          ('x₀ = 2', GraphPointStyle.filled),
          ('root ≈ 0.739085', GraphPointStyle.outlined),
        ],
      );
      expect(
        find.bySemanticsLabel(tester.l10n.nonlinearGraphLabel('cos(x) - x')),
        findsOneWidget,
      );
    });

    testWidgets('shows the start and the root on every window', (tester) async {
      for (final size in const [Size(1100, 320), Size(358, 300)]) {
        final graph = await pumpGraph(tester, solveEquation(), size: size);
        final visible = graph.controller!.value.visibleBounds(
          tester.getSize(find.byType(EquationsGraph)),
        );

        for (final point in graph.points) {
          expect(visible.contains(point.position), isTrue);
        }
      }
    });

    testWidgets('has no root when the method failed', (tester) async {
      final graph = await pumpGraph(
        tester,
        solveEquation(
          function: 'x^2 + 1',
          method: RootMethod.brent,
          starts: ['0', '1'],
        ),
      );

      expect(graph.points.map((point) => point.label), ['a = 0', 'b = 1']);
      expect(graph.guides, isEmpty);
    });

    testWidgets('follows the tangents of the Newton method', (tester) async {
      final solution = solveEquation();
      final segments = segmentsOf(await pumpGraph(tester, solution));
      final [first, second, ...] = solution.guesses;

      // One line to the curve for each guess, and one between two guesses.
      expect(segments, hasLength(5 + 4));
      expect(segments.first, (const Offset(2, 0), Offset(2, first.y)));
      expect(segments[5], (Offset(2, first.y), Offset(second.x, 0)));
    });

    testWidgets('draws the first line of the secant method once', (
      tester,
    ) async {
      final solution = solveEquation(
        method: RootMethod.secant,
        starts: ['1', '2'],
      );
      final segments = segmentsOf(await pumpGraph(tester, solution));
      final count = solution.guesses.length;

      // The line goes from the farthest start to the first guess.
      expect(segments, hasLength(count + 1 + count - 3));
      expect(segments[count], (
        Offset(solution.guesses[2].x, 0),
        solution.startPoints.last.toOffset(),
      ));
    });

    testWidgets('links the ends of the interval of the chords method', (
      tester,
    ) async {
      final solution = solveEquation(
        method: RootMethod.chords,
        starts: ['0', '1'],
      );
      final segments = segmentsOf(await pumpGraph(tester, solution));
      final count = solution.guesses.length;

      expect(segments, hasLength(count + 1 + count - 1));
      expect(segments[count], (
        solution.startPoints.first.toOffset(),
        solution.startPoints.last.toOffset(),
      ));
    });

    testWidgets('only shows the guesses of the methods without lines', (
      tester,
    ) async {
      final solution = solveEquation(
        method: RootMethod.bisection,
        starts: ['0', '1'],
      );
      final graph = await pumpGraph(tester, solution);

      expect(graph.guides, hasLength(solution.guesses.length));
    });

    testWidgets('has no lines when a start is already the root', (
      tester,
    ) async {
      final graph = await pumpGraph(
        tester,
        solveEquation(
          function: 'x',
          method: RootMethod.secant,
          starts: ['0', '1'],
        ),
      );

      expect(graph.guides, hasLength(1));
      expect(tester.takeException(), isNull);
    });
  });
}
