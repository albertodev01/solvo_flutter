import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../utils/test_material_app.dart';
import '../../utils/tester_extension.dart';

void main() {
  Future<void> pumpMessage(
    WidgetTester tester, {
    List<String> invalidTexts = const [],
    bool hasButtons = false,
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: MatrixInputMessage(
          invalidTexts: invalidTexts,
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
      await pumpMessage(tester, invalidTexts: ['foo']);

      expect(find.text(tester.l10n.matrixInvalidTitle), findsOneWidget);
      expect(find.text(tester.l10n.matrixInvalidMessage), findsOneWidget);
      expect(find.text(tester.l10n.matrixInputHint), findsNothing);
    });

    testWidgets('explains the ambiguous commas', (tester) async {
      await pumpMessage(tester, invalidTexts: ['foo', '1,000']);

      expect(find.text(tester.l10n.ambiguousCommaMessage), findsOneWidget);
      expect(find.text(tester.l10n.matrixInvalidMessage), findsNothing);
    });
  });
}
