import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<Rect> pumpContent(
    WidgetTester tester, {
    required double height,
    bool centersVertically = true,
  }) async {
    tester.setWindowSize(const Size(2000, 1000));
    await tester.pumpWidget(
      TestMaterialApp(
        child: PageScrollView(
          padding: const EdgeInsets.all(20),
          centersVertically: centersVertically,
          child: SizedBox(
            key: const Key('child'),
            width: double.infinity,
            height: height,
          ),
        ),
      ),
    );

    return tester.getRect(find.byKey(const Key('child')));
  }

  double scrollExtent(WidgetTester tester) {
    final state = tester.state<ScrollableState>(find.byType(Scrollable));
    return state.position.maxScrollExtent;
  }

  group('PageScrollView', () {
    testWidgets('centers the content in both directions without scrolling', (
      tester,
    ) async {
      final child = await pumpContent(tester, height: 400);

      expect(child.center, const Offset(1000, 500));
      expect(child.width, LimitedWidth.maxWidth);
      expect(scrollExtent(tester), 0);
    });

    testWidgets('can keep the content at the top', (tester) async {
      final child = await pumpContent(
        tester,
        height: 400,
        centersVertically: false,
      );

      expect(child.top, 20);
      expect(child.center.dx, 1000);
      expect(scrollExtent(tester), 0);
    });

    testWidgets('scrolls when the content does not fit', (tester) async {
      final child = await pumpContent(tester, height: 1500);

      expect(child.top, 20);
      expect(scrollExtent(tester), 1500 + 2 * 20 - 1000);
    });
  });
}
