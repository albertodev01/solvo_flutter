import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../utils/test_material_app.dart';

void main() {
  group('MatrixSizeControl', () {
    testWidgets('has every size and reports the tapped one', (tester) async {
      final sizes = <int>[];
      await tester.pumpWidget(
        TestMaterialApp(
          child: MatrixSizeControl(
            size: 3,
            minSize: 2,
            maxSize: 4,
            onChanged: sizes.add,
          ),
        ),
      );

      final control = tester.widget<SolvoSegmentedControl<int>>(
        find.byType(SolvoSegmentedControl<int>),
      );
      expect(control.segments.map((segment) => segment.label), [
        '2 x 2',
        '3 x 3',
        '4 x 4',
      ]);
      expect(control.selected, 3);

      await tester.tap(find.text('4 x 4'));
      expect(sizes, [4]);
    });
  });
}
