import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/matrices.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpRelated(WidgetTester tester, MatrixAnalysis analysis) {
    return tester.pumpWidget(
      TestMaterialApp(child: MatrixRelated(analysis: analysis)),
    );
  }

  group('MatrixRelated', () {
    testWidgets('shows the transpose and the inverse', (tester) async {
      await pumpRelated(tester, analyzeMatrix());

      expect(find.text('Aᵀ ='), findsOneWidget);
      expect(find.text('A⁻¹ ='), findsOneWidget);
      expect(find.text(tester.l10n.matrixInverseMissing), findsNothing);
    });

    testWidgets('explains why there is no inverse', (tester) async {
      await pumpRelated(
        tester,
        analyzeMatrix(const [
          ['1', '2'],
          ['2', '4'],
        ]),
      );

      expect(find.text('Aᵀ ='), findsOneWidget);
      expect(find.text('A⁻¹ ='), findsNothing);
      expect(find.text(tester.l10n.matrixInverseMissing), findsOneWidget);
    });
  });
}
