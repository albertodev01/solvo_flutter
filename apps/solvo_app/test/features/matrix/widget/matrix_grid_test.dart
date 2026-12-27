import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/matrix/matrix.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<List<Rect>> pumpGrid(WidgetTester tester, double width) async {
    tester.setWindowSize(Size(width, 600));
    await tester.pumpWidget(
      TestMaterialApp(
        child: MatrixGrid(
          size: 2,
          gap: 8,
          cells: List.generate(
            4,
            (index) => SizedBox(key: ValueKey(index), height: 40),
          ),
        ),
      ),
    );

    return List.generate(
      4,
      (index) => tester.getRect(find.byKey(ValueKey(index))),
    );
  }

  group('MatrixGrid', () {
    testWidgets('lays out the cells row by row', (tester) async {
      final [first, second, third, _] = await pumpGrid(tester, 800);

      expect(second.left - first.right, 8);
      expect(third.top - first.bottom, 8);
      expect(third.left, first.left);
    });

    testWidgets('limits the width of the cells', (tester) async {
      final wide = await pumpGrid(tester, 800);
      expect(wide.first.width, MatrixGrid.maxCellWidth);

      final narrow = await pumpGrid(tester, 132);
      expect(narrow.first.width, 50);
    });
  });
}
