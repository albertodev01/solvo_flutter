import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/plot/plot.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpSheet(WidgetTester tester, {VoidCallback? onAdd}) async {
    tester.setWindowSize(phoneSize);
    await tester.pumpWidget(
      TestMaterialApp(
        child: FunctionsSheet(
          list: FunctionList(
            functions: [PlotFunction(id: 0, text: 'x', colorIndex: 0)],
            onChanged: (_, _) {},
            onVisibilityToggled: (_) {},
            onRemoved: (_) {},
          ),
          onAdd: onAdd ?? () {},
        ),
      ),
    );
  }

  group('FunctionsSheet', () {
    testWidgets('calls onAdd from the button', (tester) async {
      var calls = 0;
      await pumpSheet(tester, onAdd: () => calls++);

      await tester.tap(find.text(tester.l10n.plotAddActionShort));

      expect(calls, 1);
    });

    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      testWidgets('can be dragged up and back (${kind.name})', (tester) async {
        await pumpSheet(tester);
        final title = find.text(tester.l10n.plotFunctionsTitle);
        final start = tester.getTopLeft(title).dy;

        await tester.drag(title, const Offset(0, 200), kind: kind);
        await tester.pumpAndSettle();

        expect(tester.getTopLeft(title).dy, start);

        await tester.drag(title, const Offset(0, -400), kind: kind);
        await tester.pumpAndSettle();

        expect(tester.getTopLeft(title).dy, lessThan(start - 200));

        await tester.drag(title, const Offset(0, 400), kind: kind);
        await tester.pumpAndSettle();

        expect(tester.getTopLeft(title).dy, start);
      });
    }

    testWidgets('lets a mouse select the text of a function', (tester) async {
      await pumpSheet(tester);
      final text = tester.getRect(find.text('x'));

      await tester.dragFrom(
        text.centerLeft,
        const Offset(100, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();

      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.controller.selection.textInside('x'), 'x');
    });
  });
}
