import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_app/l10n/generated/app_localizations_it.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/matrices.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  late List<Decomposition> selections;

  setUp(() => selections = []);

  Future<void> pumpDecompositions(
    WidgetTester tester, {
    required Decomposition selected,
    MatrixAnalysis? analysis,
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: MatrixDecompositions(
          analysis: analysis ?? analyzeMatrix(),
          selected: selected,
          onSelected: selections.add,
        ),
      ),
    );
  }

  group('MatrixDecompositions', () {
    testWidgets('shows the factors of the selected one', (tester) async {
      await pumpDecompositions(tester, selected: Decomposition.lu);

      for (final name in ['P =', 'L =', 'U =']) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.text(tester.l10n.matrixLuDescription), findsOneWidget);
      expect(find.byType(SolvoFeedback), findsNothing);
    });

    testWidgets('follows the language of the application', (tester) async {
      Future<void> pumpIn(Locale locale) {
        return tester.pumpWidget(
          TestMaterialApp(
            locale: locale,
            child: MatrixDecompositions(
              analysis: analyzeMatrix(),
              selected: Decomposition.lu,
              onSelected: selections.add,
            ),
          ),
        );
      }

      await pumpIn(const Locale('en'));
      await pumpIn(const Locale('it'));
      await tester.pumpAndSettle();

      final label = Decomposition.eigen.label(AppLocalizationsIt());
      expect(label, isNot(Decomposition.eigen.label(tester.l10n)));
      expect(find.text(label), findsOneWidget);
    });

    testWidgets('warns when Cholesky is not available', (tester) async {
      await pumpDecompositions(
        tester,
        selected: Decomposition.cholesky,
        analysis: analyzeMatrix(const [
          ['4', '9'],
          ['1', '3'],
        ]),
      );

      expect(find.byType(MatrixFactors), findsNothing);
      final feedback = tester.widget<SolvoFeedback>(
        find.byType(SolvoFeedback),
      );
      expect(feedback.variant, SolvoFeedbackVariant.warning);
      expect(feedback.title, tester.l10n.matrixCholeskyMissingTitle);
      expect(feedback.message, tester.l10n.matrixCholeskyNotSymmetric);
    });

    testWidgets('shows the factors of Cholesky without a warning', (
      tester,
    ) async {
      await pumpDecompositions(tester, selected: Decomposition.cholesky);

      expect(find.byType(MatrixFactors), findsOneWidget);
      expect(find.byType(SolvoFeedback), findsNothing);
    });

    testWidgets('explains why there are no eigenvectors', (tester) async {
      await pumpDecompositions(
        tester,
        selected: Decomposition.eigen,
        analysis: analyzeMatrix(const [
          ['1', '1'],
          ['0', '1'],
        ]),
      );

      expect(find.byType(MatrixFactors), findsNothing);
      expect(find.text(tester.l10n.matrixEigenMissing), findsOneWidget);
    });

    testWidgets('reports the tapped one', (tester) async {
      await pumpDecompositions(tester, selected: Decomposition.lu);

      await tester.tap(find.text('SVD'));

      expect(selections, [Decomposition.svd]);
    });
  });
}
