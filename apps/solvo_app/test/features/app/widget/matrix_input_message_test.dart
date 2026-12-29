import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpMessage(
    WidgetTester tester, {
    bool hasInvalidCells = false,
    bool hasButtons = false,
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: MatrixInputMessage(
          hasInvalidCells: hasInvalidCells,
          hasButtons: hasButtons,
        ),
      ),
    );
  }

  group('MatrixInputMessage', () {
    testWidgets('says how to type the values', (tester) async {
      await pumpMessage(tester);
      expect(find.text(tester.l10n.matrixInputHint), findsOneWidget);

      await pumpMessage(tester, hasButtons: true);
      expect(find.text(tester.l10n.matrixTapHint), findsOneWidget);
      expect(find.byType(SolvoFeedback), findsNothing);
    });

    testWidgets('says how to fix the cells that are not valid', (tester) async {
      await pumpMessage(tester, hasInvalidCells: true);

      expect(find.text(tester.l10n.matrixInvalidTitle), findsOneWidget);
      expect(find.text(tester.l10n.matrixInvalidMessage), findsOneWidget);
      expect(find.text(tester.l10n.matrixInputHint), findsNothing);
    });
  });
}
