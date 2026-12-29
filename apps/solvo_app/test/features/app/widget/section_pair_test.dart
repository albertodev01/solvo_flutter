import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<(Rect, Rect)> pumpPair(
    WidgetTester tester,
    double width, {
    int firstFlex = 1,
  }) async {
    tester.setWindowSize(Size(width, 600));
    await tester.pumpWidget(
      TestMaterialApp(
        child: SectionPair(
          first: const SizedBox(key: ValueKey(0), height: 100),
          second: const SizedBox(key: ValueKey(1), height: 60),
          firstFlex: firstFlex,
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

    testWidgets('gives each section its part of the width', (tester) async {
      final (first, second) = await pumpPair(
        tester,
        SectionPair.minWidth,
        firstFlex: 3,
      );

      expect(first.width, closeTo(second.width * 3, 1e-6));
      expect(first.height, second.height);
    });

    testWidgets('is stacked when narrow', (tester) async {
      final (first, second) = await pumpPair(tester, SectionPair.minWidth - 1);

      expect(first.left, second.left);
      expect(second.top, greaterThan(first.bottom));
    });
  });
}
