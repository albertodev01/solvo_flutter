import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<(Rect, Rect)> pumpPair(WidgetTester tester, double width) async {
    tester.setWindowSize(Size(width, 600));
    await tester.pumpWidget(
      const TestMaterialApp(
        child: SectionPair(
          first: SizedBox(key: ValueKey(0), height: 100),
          second: SizedBox(key: ValueKey(1), height: 60),
        ),
      ),
    );

    return (
      tester.getRect(find.byKey(const ValueKey(0))),
      tester.getRect(find.byKey(const ValueKey(1))),
    );
  }

  group('SectionPair', () {
    testWidgets('is side by side with equal heights when wide', (
      tester,
    ) async {
      final (first, second) = await pumpPair(tester, SectionPair.minWidth);

      expect(first.top, second.top);
      expect(first.size, second.size);
    });

    testWidgets('is stacked when narrow', (tester) async {
      final (first, second) = await pumpPair(tester, SectionPair.minWidth - 1);

      expect(first.left, second.left);
      expect(second.top, greaterThan(first.bottom));
    });
  });
}
