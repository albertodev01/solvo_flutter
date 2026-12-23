import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/home/home.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpList(WidgetTester tester, List<HistoryEntry> entries) {
    tester.setWindowSize(desktopSize);

    return tester.pumpWidget(
      TestMaterialApp(child: HistoryList(entries: entries)),
    );
  }

  group('HistoryList', () {
    testWidgets('shows a message when there are no calculations', (
      tester,
    ) async {
      await pumpList(tester, const []);

      expect(find.text(tester.l10n.homeHistoryEmpty), findsOneWidget);
    });

    testWidgets('shows the input, the tool and the result', (tester) async {
      await pumpList(tester, const [
        (
          tool: AppDestination.nonlinear,
          input: 'cos(x) − x = 0',
          result: '0.739085',
        ),
      ]);

      expect(find.text('cos(x) − x = 0'), findsOneWidget);
      expect(find.text(tester.l10n.destinationNonlinear), findsOneWidget);
      expect(find.text('0.739085'), findsOneWidget);
      expect(find.text(tester.l10n.homeHistoryEmpty), findsNothing);
    });

    testWidgets('shows only the 10 most recent calculations', (tester) async {
      await pumpList(
        tester,
        List.generate(
          12,
          (index) => (
            tool: AppDestination.polynomial,
            input: 'input $index',
            result: 'result $index',
          ),
        ),
      );

      expect(find.textContaining('input'), findsNWidgets(10));
      expect(find.text('input 0'), findsOneWidget);
      expect(find.text('input 9'), findsOneWidget);
      expect(find.text('input 10'), findsNothing);
    });
  });
}
