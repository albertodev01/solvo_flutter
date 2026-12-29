import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/result/result.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';

import '../../../utils/nonlinear.dart';
import '../../../utils/test_material_app.dart';

void main() {
  group('GuessTable', () {
    testWidgets('has a row for each guess', (tester) async {
      final solution = solveEquation();
      await tester.pumpWidget(
        TestMaterialApp(child: GuessTable(guesses: solution.guesses)),
      );

      final table = tester.widget<ResultTable>(find.byType(ResultTable));
      expect(table.headers, ['n', 'xₙ', 'f(xₙ)']);
      expect(table.scrollable, isFalse);
      expect(table.rows.map((row) => row.map((cell) => cell.text)), [
        ['0', '2', '-2.42'],
        ['1', '0.7345361688', '0.00761'],
        ['2', '0.7390897242', '-7.68×10⁻⁶'],
        ['3', '0.7390851332', '-7.79×10⁻¹²'],
        ['4', '0.7390851332', '0'],
      ]);
    });
  });
}
