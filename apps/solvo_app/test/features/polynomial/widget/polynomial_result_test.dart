import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/result/result.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/polynomials.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpResult(
    WidgetTester tester, {
    PolynomialSolution? solution,
    bool hasFailed = false,
    bool fillsHeight = false,
    double? height,
  }) {
    final result = PolynomialResult(
      solution: solution,
      hasFailed: hasFailed,
      fillsHeight: fillsHeight,
    );
    tester.setWindowSize(desktopSize);

    return tester.pumpWidget(
      TestMaterialApp(
        child: Center(
          child: SizedBox(
            width: 540,
            height: height,
            child: fillsHeight ? result : SingleChildScrollView(child: result),
          ),
        ),
      ),
    );
  }

  group('PolynomialResult', () {
    testWidgets('says what to do before the first calculation', (tester) async {
      await pumpResult(tester);

      expect(find.byType(EmptyResult), findsOneWidget);
      expect(find.text(tester.l10n.polynomialEmptyMessage), findsOneWidget);
    });

    testWidgets('explains why there are no roots', (tester) async {
      await pumpResult(tester, hasFailed: true);

      expect(find.text(tester.l10n.polynomialFailedTitle), findsOneWidget);
      expect(find.byType(EmptyResult), findsNothing);
    });

    testWidgets('has the roots above the properties', (tester) async {
      await pumpResult(tester, solution: solvePolynomial());
      final tops = [
        'x₁ = -2',
        'x₂ = 1',
        'x₃ = 3',
        tester.l10n.polynomialRootsLabel,
        tester.l10n.polynomialFactorsLabel,
        tester.l10n.polynomialDerivativeLabel,
      ].map((text) => tester.getTopLeft(find.text(text)).dy).toList();

      expect(tops, [...tops]..sort());
      expect(tops.toSet(), hasLength(tops.length));
      expect(find.text('3 real'), findsOneWidget);
      expect(find.text('900'), findsOneWidget);
      expect(find.text('3x² - 4x - 5'), findsOneWidget);
    });

    testWidgets('counts real and complex roots', (tester) async {
      await pumpResult(tester, solution: solvePolynomial(longEquation));
      expect(find.text('3 real, 4 complex'), findsOneWidget);

      await pumpResult(tester, solution: solvePolynomial(['1', '0', '1']));
      expect(find.text('2 complex'), findsOneWidget);
    });

    testWidgets('has one tile for a repeated root', (tester) async {
      await pumpResult(tester, solution: solvePolynomial(['1', '-2', '1']));

      expect(find.text('x₁ = 1'), findsOneWidget);
      expect(find.text('×2'), findsOneWidget);
      expect(find.text('2 real'), findsOneWidget);
    });

    testWidgets('has no discriminant for linear equations', (tester) async {
      await pumpResult(tester, solution: solvePolynomial(['2', '1']));

      expect(find.text(tester.l10n.polynomialNotDefined), findsOneWidget);
    });

    testWidgets('is centered when there is room', (tester) async {
      await pumpResult(
        tester,
        solution: solvePolynomial(),
        fillsHeight: true,
        height: 800,
      );
      final card = tester.getRect(find.byType(PolynomialResult));
      final panel = tester.getRect(find.byType(ScrollPanel));

      expect(card.height, 800);
      expect(panel.height, lessThan(700));
      expect(panel.center.dy, closeTo(card.center.dy, 1));
    });

    testWidgets('scrolls otherwise, from the first root of each equation', (
      tester,
    ) async {
      Future<void> pumpSmall(List<String> coefficients) => pumpResult(
        tester,
        solution: solvePolynomial(coefficients),
        fillsHeight: true,
        height: 450,
      );
      final last = find.text(tester.l10n.polynomialDerivativeLabel);

      await pumpSmall(longEquation);
      final card = tester.getRect(find.byType(PolynomialResult));
      expect(tester.getRect(last).top, greaterThan(card.bottom));

      await tester.scrollUntilVisible(
        last,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.getRect(last).bottom, lessThan(card.bottom));

      await pumpSmall([...longEquation.take(7), '0']);
      expect(tester.getRect(last).top, greaterThan(card.bottom));
    });
  });
}
