import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/home/home.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  group('ClearHistoryButton', () {
    late int clearCount;

    setUp(() => clearCount = 0);

    Future<void> openDialog(WidgetTester tester) async {
      await tester.pumpWidget(
        TestMaterialApp(
          child: ClearHistoryButton(onCleared: () => clearCount++),
        ),
      );
      await tester.tap(find.text(tester.l10n.homeHistoryClearAction));
      await tester.pumpAndSettle();
    }

    testWidgets('asks for confirmation', (tester) async {
      await openDialog(tester);

      expect(find.text(tester.l10n.homeHistoryClearTitle), findsOneWidget);
      expect(find.text(tester.l10n.homeHistoryClearMessage), findsOneWidget);
      expect(clearCount, 0);
    });

    testWidgets('clears the history when the user confirms', (tester) async {
      await openDialog(tester);

      await tester.tap(find.text(tester.l10n.homeHistoryClearConfirm));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(clearCount, 1);
    });

    testWidgets('keeps the history when the user cancels', (tester) async {
      await openDialog(tester);

      await tester.tap(find.text(tester.l10n.homeHistoryClearCancel));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(clearCount, 0);
    });

    testWidgets('keeps the history when the dialog is dismissed', (
      tester,
    ) async {
      await openDialog(tester);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(clearCount, 0);
    });
  });
}
