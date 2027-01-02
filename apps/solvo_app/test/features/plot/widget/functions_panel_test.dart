import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<List<String>> pumpPanel(
    WidgetTester tester, {
    double listHeight = 50,
    double textScale = 1,
    Size size = phoneSize,
    double keyboardHeight = 0,
  }) async {
    final calls = <String>[];
    tester.setWindowSize(size);
    await tester.pumpWidget(
      TestMaterialApp(
        child: MediaQuery(
          data: MediaQueryData(
            size: size,
            viewInsets: EdgeInsets.only(bottom: keyboardHeight),
            textScaler: TextScaler.linear(textScale),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: FunctionsPanel(
              list: SizedBox(key: const Key('list'), height: listHeight),
              onAdd: () => calls.add('add'),
              onDone: () => calls.add('done'),
            ),
          ),
        ),
      ),
    );

    return calls;
  }

  group('FunctionsPanel', () {
    testWidgets('reports the taps on its buttons', (tester) async {
      final calls = await pumpPanel(tester);

      await tester.tap(find.text(tester.l10n.plotAddActionShort));
      await tester.tap(find.text(tester.l10n.plotDoneAction));

      expect(calls, ['add', 'done']);
    });

    testWidgets('disables the button when there is no room for a function', (
      tester,
    ) async {
      await tester.pumpWidget(
        TestMaterialApp(
          child: FunctionsPanel(
            list: const SizedBox(),
            onAdd: null,
            onDone: () {},
          ),
        ),
      );

      final button = tester.widget<SolvoButton>(
        find.widgetWithText(SolvoButton, tester.l10n.plotAddActionShort),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('is as tall as a short list', (tester) async {
      await pumpPanel(tester);
      final height = tester.getSize(find.byType(FunctionsPanel)).height;

      await pumpPanel(tester, listHeight: 80);

      expect(
        tester.getSize(find.byType(FunctionsPanel)).height,
        height + 30,
      );
    });

    testWidgets('scrolls a long list below the buttons', (tester) async {
      await pumpPanel(tester, listHeight: 2000);
      final done = find.text(tester.l10n.plotDoneAction);
      final top = tester.getRect(done).top;
      expect(
        tester.getSize(find.byType(FunctionsPanel)).height,
        phoneSize.height * FunctionsPanel.maxHeightFraction,
      );

      final list = find.byKey(const Key('list'));
      final before = tester.getRect(list).top;
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -200),
      );
      await tester.pump();

      expect(tester.getRect(list).top, lessThan(before));
      expect(tester.getRect(done).top, top);
    });

    testWidgets('has room for a function on phones held sideways', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        listHeight: 2000,
        size: phoneSize.flipped,
        keyboardHeight: 200,
      );

      final list = tester.getSize(find.byType(SingleChildScrollView));
      expect(tester.takeException(), isNull);
      expect(list.height, greaterThan(48));
    });

    testWidgets('does not overflow with a large text', (tester) async {
      await pumpPanel(tester, textScale: 3);

      expect(tester.takeException(), isNull);
    });
  });
}
