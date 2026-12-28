import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';

void main() {
  Future<void> pumpPanel(WidgetTester tester, {required double height}) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: ScrollPanel(
              child: SizedBox(height: height, child: const Text('content')),
            ),
          ),
        ),
      ),
    );
  }

  group('ScrollPanel', () {
    testWidgets('is as tall as its content when there is room', (tester) async {
      await pumpPanel(tester, height: 120);

      expect(tester.getSize(find.byType(ScrollPanel)).height, 120);
    });

    testWidgets('scrolls with a visible scrollbar otherwise', (tester) async {
      await pumpPanel(tester, height: 500);
      final before = tester.getTopLeft(find.text('content')).dy;

      await tester.drag(find.byType(ScrollPanel), const Offset(0, -100));
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(ScrollPanel)).height, 200);
      expect(tester.getTopLeft(find.text('content')).dy, lessThan(before));
      expect(
        tester.widget<Scrollbar>(find.byType(Scrollbar)).thumbVisibility,
        isTrue,
      );
    });
  });
}
