import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_value_tile_showcase.dart';

void main() {
  Future<void> pumpShowcase(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: const Scaffold(body: SolvoValueTileShowcase()),
      ),
    );
  }

  group('SolvoValueTileShowcase', () {
    testWidgets('shows every size and a highlighted tile', (tester) async {
      await pumpShowcase(tester);
      final tiles = tester.widgetList<SolvoValueTile>(
        find.byType(SolvoValueTile),
      );

      expect(
        tiles.map((tile) => tile.size).toSet(),
        SolvoValueTileSize.values.toSet(),
      );
      expect(tiles.where((tile) => tile.highlighted), hasLength(1));
    });
  });
}
