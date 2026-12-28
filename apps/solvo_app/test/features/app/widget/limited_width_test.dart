import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/tester_extension.dart';

void main() {
  Future<Rect> pumpContent(WidgetTester tester, Size size) async {
    tester.setWindowSize(size);
    await tester.pumpWidget(
      const LimitedWidth(
        child: SizedBox(
          key: Key('child'),
          width: double.infinity,
          height: 100,
        ),
      ),
    );

    return tester.getRect(find.byKey(const Key('child')));
  }

  group('LimitedWidth', () {
    testWidgets('fills windows narrower than the limit', (tester) async {
      final child = await pumpContent(tester, phoneSize);

      expect(child, Rect.fromLTWH(0, 0, phoneSize.width, 100));
    });

    testWidgets('centers the child at the top of wider windows', (
      tester,
    ) async {
      final child = await pumpContent(tester, const Size(2400, 900));

      expect(child.width, LimitedWidth.maxWidth);
      expect(child.left, 2400 - child.right);
      expect(child.top, 0);
    });
  });
}
