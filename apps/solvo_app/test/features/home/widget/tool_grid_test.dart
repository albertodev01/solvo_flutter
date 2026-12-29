import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/home/home.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpGrid(
    WidgetTester tester,
    double width, {
    bool compact = false,
    ValueChanged<AppDestination>? onToolSelected,
  }) {
    tester.setWindowSize(Size(width, 2000));

    return tester.pumpWidget(
      TestMaterialApp(
        child: ToolGrid(
          compact: compact,
          onToolSelected: onToolSelected ?? (_) {},
        ),
      ),
    );
  }

  List<Rect> cards(WidgetTester tester) {
    return find
        .byType(ToolCard)
        .evaluate()
        .map((card) => tester.getRect(find.byWidget(card.widget)))
        .toList();
  }

  int columns(WidgetTester tester) {
    return cards(tester).map((rect) => rect.left).toSet().length;
  }

  group('ToolGrid', () {
    testWidgets('reports every tool when tapped', (tester) async {
      final selections = <AppDestination>[];
      await pumpGrid(tester, 1000, onToolSelected: selections.add);

      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byType(ToolCard).at(i));
      }

      expect(selections, AppDestination.values.skip(1));
    });

    testWidgets('has from one to three columns', (tester) async {
      await pumpGrid(tester, 400);
      expect(columns(tester), 1);

      await pumpGrid(tester, 600);
      expect(columns(tester), 2);

      await pumpGrid(tester, 1600);
      expect(columns(tester), 3);
    });

    testWidgets('has one or two columns when compact', (tester) async {
      await pumpGrid(tester, 311, compact: true);
      expect(columns(tester), 1);

      await pumpGrid(tester, 312, compact: true);
      expect(columns(tester), 2);

      await pumpGrid(tester, 599, compact: true);
      expect(columns(tester), 2);
    });

    testWidgets('gives the cards of a row the same height', (tester) async {
      await pumpGrid(tester, 600);
      final [first, second, ...] = cards(tester);

      expect(first.top, second.top);
      expect(first.height, second.height);
    });
  });
}
