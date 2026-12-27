import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';

void main() {
  group('EqualHeightGrid', () {
    testWidgets('gives the children of a row the same size', (tester) async {
      await tester.pumpWidget(
        const TestMaterialApp(
          child: EqualHeightGrid(
            columns: 2,
            gap: 8,
            children: [
              SizedBox(key: ValueKey(0), height: 20),
              SizedBox(key: ValueKey(1), height: 50),
              SizedBox(key: ValueKey(2), height: 30),
            ],
          ),
        ),
      );
      final [first, second, third] = List.generate(
        3,
        (index) => tester.getRect(find.byKey(ValueKey(index))),
      );

      expect(first.size, second.size);
      expect(second.left - first.right, 8);
      expect((third.width, third.height), (first.width, 30));
      expect(third.top - first.bottom, 8);
    });
  });
}
