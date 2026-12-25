import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/plot/plot.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  group('FunctionList', () {
    testWidgets('reports the identifier of the changed function', (
      tester,
    ) async {
      final calls = <Object>[];
      await tester.pumpWidget(
        TestMaterialApp(
          child: FunctionList(
            functions: [
              PlotFunction(id: 7, text: 'x', colorIndex: 0),
              PlotFunction(id: 9, text: '2x', colorIndex: 1),
            ],
            onChanged: (id, text) => calls.add((id, text)),
            onVisibilityToggled: (id) => calls.add(('visibility', id)),
            onRemoved: (id) => calls.add(('removed', id)),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField).last, '3x');
      await tester.tap(find.byTooltip(tester.l10n.plotHideAction(1)));
      await tester.tap(find.byTooltip(tester.l10n.plotRemoveAction(2)));

      expect(calls, [(9, '3x'), ('visibility', 7), ('removed', 9)]);
      expect(find.text(tester.l10n.plotEmptyMessage), findsNothing);
    });

    testWidgets('says what to do when there are no functions', (tester) async {
      await tester.pumpWidget(
        TestMaterialApp(
          child: FunctionList(
            functions: const [],
            onChanged: (_, _) {},
            onVisibilityToggled: (_) {},
            onRemoved: (_) {},
          ),
        ),
      );

      expect(find.text(tester.l10n.plotEmptyMessage), findsOneWidget);
      expect(find.byType(FunctionField), findsNothing);
    });
  });
}
