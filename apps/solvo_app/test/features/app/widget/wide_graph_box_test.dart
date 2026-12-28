import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

void main() {
  Future<void> pumpBox(WidgetTester tester, double width) {
    return tester.pumpWidget(
      Center(
        child: SizedBox(
          width: width,
          child: const WideGraphBox(child: SizedBox.expand(key: Key('child'))),
        ),
      ),
    );
  }

  group('WideGraphBox', () {
    testWidgets('is half as tall as wide', (tester) async {
      await pumpBox(tester, 780);

      expect(tester.getSize(find.byKey(const Key('child'))).height, 390);
    });

    testWidgets('has a minimum height when it is narrow', (tester) async {
      await pumpBox(tester, 400);

      expect(
        tester.getSize(find.byKey(const Key('child'))).height,
        WideGraphBox.minHeight,
      );
    });
  });
}
