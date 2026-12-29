import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/systems.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpCard(
    WidgetTester tester,
    SystemSolution? solution, {
    SystemWorkLayout layout = SystemWorkLayout.belowSolution,
  }) {
    tester.setWindowSize(const Size(800, 3000));

    return tester.pumpWidget(
      TestMaterialApp(
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: layout == SystemWorkLayout.besideSolution ? 460 : null,
            child: SystemWorkCard(solution: solution, layout: layout),
          ),
        ),
      ),
    );
  }

  group('SystemWorkCard', () {
    testWidgets('says what appears here without a solution', (tester) async {
      await pumpCard(tester, null);

      expect(find.text(tester.l10n.systemStepsLabel), findsOneWidget);
      expect(find.text(tester.l10n.systemWorkEmptyMessage), findsOneWidget);
    });

    testWidgets('has the elimination and the back substitution', (
      tester,
    ) async {
      await pumpCard(tester, solveSystem());

      expect(find.text(tester.l10n.systemEliminationTitle), findsOneWidget);
      expect(
        find.text(tester.l10n.systemBackSubstitutionTitle),
        findsOneWidget,
      );
      expect(find.byType(MatrixFactors), findsOneWidget);
      expect(find.text('x₁ = (5 - x₂) / 4 = 1'), findsOneWidget);
    });

    testWidgets('has the LU factors with the order of the rows', (
      tester,
    ) async {
      await pumpCard(tester, solveSystem(method: SystemMethod.lu));
      expect(find.text(tester.l10n.systemLuFactorsTitle), findsOneWidget);
      expect(find.text('A = L · U'), findsOneWidget);

      await pumpCard(
        tester,
        solveSystem(
          rows: const [
            ['1', '3', '4'],
            ['4', '1', '5'],
          ],
          method: SystemMethod.lu,
        ),
      );
      expect(
        find.text(tester.l10n.systemRowOrder('P · A = L · U', '2, 1')),
        findsOneWidget,
      );
    });

    testWidgets('has the Cholesky factors', (tester) async {
      await pumpCard(tester, solveSystem(method: SystemMethod.cholesky));

      expect(find.text(tester.l10n.systemCholeskyFactorsTitle), findsOneWidget);
      expect(find.text('A = L · Lᵀ'), findsOneWidget);
    });

    testWidgets('limits the height of the steps, except on phones', (
      tester,
    ) async {
      final solution = solveSystem(method: SystemMethod.jacobi);

      for (final layout in SystemWorkLayout.values) {
        await pumpCard(tester, solution, layout: layout);
        final isPhone = layout == SystemWorkLayout.phone;
        final height = tester.getSize(find.byType(StepTable)).height;

        expect(
          tester.widget<StepTable>(find.byType(StepTable)).scrollable,
          !isPhone,
        );
        expect(height, isPhone ? greaterThan(400) : lessThan(400));
        expect(find.text(tester.l10n.systemStepsNote), findsOneWidget);
      }
    });

    testWidgets('is as tall as the solution beside it', (tester) async {
      for (final method in [SystemMethod.gauss, SystemMethod.jacobi]) {
        await pumpCard(
          tester,
          solveSystem(method: method),
          layout: SystemWorkLayout.besideSolution,
        );

        expect(tester.getSize(find.byType(SystemWorkCard)).height, 460);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
