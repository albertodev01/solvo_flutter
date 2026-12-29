import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/matrices/matrices.dart';

import '../../utils/test_material_app.dart';
import '../../utils/tester_extension.dart';

void main() {
  Future<List<Rect>> pumpGrid(WidgetTester tester, double width) async {
    tester.setWindowSize(Size(width, 600));
    await tester.pumpWidget(
      TestMaterialApp(
        child: MatrixGrid(
          columnCount: 2,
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

    testWidgets('has the names of the columns and a line before the last one', (
      tester,
    ) async {
      await tester.pumpWidget(
        TestMaterialApp(
          child: MatrixGrid(
            columnCount: 3,
            gap: 8,
            headers: const ['x₁', 'x₂', 'b'],
            isAugmented: true,
            cells: List.generate(
              6,
              (index) => SizedBox(key: ValueKey(index), height: 40),
            ),
          ),
        ),
      );
      final cells = List.generate(
        6,
        (index) => tester.getRect(find.byKey(ValueKey(index))),
      );

      expect(cells[1].left - cells.first.right, 8);
      // The line is 2 pixels wide, with the usual space on both sides.
      expect(cells[2].left - cells[1].right, 18);
      expect(cells.map((cell) => cell.width).toSet(), hasLength(1));
      expect(cells[3].left, cells.first.left);
      for (final (index, name) in ['x₁', 'x₂', 'b'].indexed) {
        final header = tester.getRect(find.text(name));
        expect(header.center.dx, closeTo(cells[index].center.dx, 1e-6));
        expect(header.bottom, lessThanOrEqualTo(cells[index].top));
      }
    });

    testWidgets('limits the width of the cells', (tester) async {
      final wide = await pumpGrid(tester, 800);
      expect(wide.first.width, MatrixGrid.maxCellWidth);

      final narrow = await pumpGrid(tester, 132);
      expect(narrow.first.width, 50);
    });
  });
}
