import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/layout/layout.dart';

import '../../utils/test_material_app.dart';
import '../../utils/tester_extension.dart';

void main() {
  Future<void> pumpPage(
    WidgetTester tester, {
    int sectionCount = 4,
    double height = 600,
  }) {
    tester.setWindowSize(const Size(400, 800));

    return tester.pumpWidget(
      TestMaterialApp(
        child: LazyPageScrollView(
          padding: const EdgeInsets.all(20),
          spacing: 10,
          header: SizedBox(key: const Key('header'), height: height),
          sections: List.generate(
            sectionCount,
            (index) => SizedBox(key: Key('$index'), height: height),
          ),
        ),
      ),
    );
  }

  ScrollPosition position(WidgetTester tester) {
    return tester.state<ScrollableState>(find.byType(Scrollable)).position;
  }

  group('LazyPageScrollView', () {
    testWidgets('has the padding around and the spacing between', (
      tester,
    ) async {
      await pumpPage(tester, sectionCount: 2, height: 100);

      expect(
        tester.getRect(find.byKey(const Key('header'))),
        const Rect.fromLTWH(20, 20, 360, 100),
      );
      expect(
        tester.getRect(find.byKey(const Key('0'))),
        const Rect.fromLTWH(20, 130, 360, 100),
      );
      expect(
        tester.getRect(find.byKey(const Key('1'))),
        const Rect.fromLTWH(20, 240, 360, 100),
      );
      expect(position(tester).maxScrollExtent, 0);
    });

    testWidgets('has the padding below the last section', (tester) async {
      await pumpPage(tester);
      await tester.scrollUntilVisible(find.byKey(const Key('3')), 300);
      position(tester).jumpTo(position(tester).maxScrollExtent);
      await tester.pump();

      expect(tester.getRect(find.byKey(const Key('3'))).bottom, 800 - 20);
    });

    testWidgets('only builds the sections near the screen', (tester) async {
      await pumpPage(tester);

      expect(find.byKey(const Key('0')), findsOneWidget);
      expect(find.byKey(const Key('2'), skipOffstage: false), findsNothing);
      expect(find.byKey(const Key('3'), skipOffstage: false), findsNothing);
    });

    testWidgets('can scroll back to the header from the end', (tester) async {
      await pumpPage(tester);
      final header = tester.element(
        find.byKey(const Key('header'), skipOffstage: false),
      );
      await tester.scrollUntilVisible(find.byKey(const Key('3')), 300);
      expect(find.byKey(const Key('0'), skipOffstage: false), findsNothing);
      expect(header.mounted, isTrue);

      await Scrollable.ensureVisible(header);
      await tester.pump();

      expect(tester.getRect(find.byKey(const Key('header'))).top, 0);
    });
  });
}
