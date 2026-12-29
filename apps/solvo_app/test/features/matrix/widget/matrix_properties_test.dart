import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/matrices.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpProperties(
    WidgetTester tester,
    MatrixAnalysis? analysis,
  ) {
    return tester.pumpWidget(
      TestMaterialApp(child: MatrixProperties(analysis: analysis)),
    );
  }

  Map<String, String> tilesOf(WidgetTester tester) {
    return {
      for (final tile in tester.widgetList<SolvoValueTile>(
        find.byType(SolvoValueTile),
      ))
        tile.label: tile.value,
    };
  }

  group('MatrixProperties', () {
    testWidgets('says what to do before the first analysis', (tester) async {
      await pumpProperties(tester, null);

      expect(tilesOf(tester), {tester.l10n.matrixEmptyMessage: '—'});
    });

    testWidgets('shows the properties of a real matrix', (tester) async {
      await pumpProperties(tester, analyzeMatrix());

      expect(tilesOf(tester), {
        'Determinant': '11',
        'Rank': '2',
        'Trace': '7',
        'Symmetric': 'Yes',
        'Diagonal': 'No',
        'Invertible': 'Yes',
      });
      expect(find.text('2.38197'), findsOneWidget);
      expect(find.text('4.61803'), findsOneWidget);
      expect(find.text('λ² - 7λ + 11'), findsOneWidget);
    });

    testWidgets('calls complex matrices Hermitian', (tester) async {
      await pumpProperties(
        tester,
        analyzeMatrix(const [
          ['1', 'i'],
          ['-i', '1'],
        ]),
      );

      expect(tilesOf(tester), containsPair('Hermitian', 'Yes'));
      expect(tilesOf(tester), containsPair('Invertible', 'No'));
      expect(tilesOf(tester), isNot(contains('Symmetric')));
    });

    testWidgets('has fewer columns of properties on phones', (tester) async {
      for (final (size, columns) in [(phoneSize, 2), (desktopSize, 3)]) {
        tester.setWindowSize(size);
        await pumpProperties(tester, analyzeMatrix());

        expect(
          tester
              .widgetList<EqualHeightGrid>(find.byType(EqualHeightGrid))
              .map((grid) => grid.columns),
          [columns, 2],
        );
      }
    });
  });
}
