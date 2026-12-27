import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

import '../../../utils/history.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpList(WidgetTester tester, List<HistoryItem> items) {
    tester.setWindowSize(desktopSize);

    return tester.pumpWidget(
      TestMaterialApp(child: HistoryList(items: items)),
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
          entry: HistoryEntry(
            tool: 'nonlinear',
            input: 'cos(x) - x = 0',
            result: '0.739085',
          ),
        ),
      ]);

      expect(find.text('cos(x) - x = 0'), findsOneWidget);
      expect(find.text(tester.l10n.destinationNonlinear), findsOneWidget);
      expect(find.text('0.739085'), findsOneWidget);
      expect(find.text(tester.l10n.homeHistoryEmpty), findsNothing);
    });

    testWidgets('shows the calculations in the given order', (tester) async {
      final items = [2, 1].map(
        (index) => (
          tool: AppDestination.polynomial,
          entry: createHistoryEntry(index),
        ),
      );
      await pumpList(tester, items.toList());

      final [top, bottom] = items
          .map((item) => tester.getTopLeft(find.text(item.entry.input)).dy)
          .toList();
      expect(top, lessThan(bottom));
    });
  });
}
