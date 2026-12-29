import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';

void main() {
  group('EmptyResult', () {
    testWidgets('shows the message in place of a value', (tester) async {
      await tester.pumpWidget(
        const TestMaterialApp(
          child: EmptyResult(
            message: 'Enter a function',
            size: SolvoValueTileSize.large,
          ),
        ),
      );

      final tile = tester.widget<SolvoValueTile>(find.byType(SolvoValueTile));
      expect(tile.label, 'Enter a function');
      expect(tile.value, missingValue);
      expect(tile.size, SolvoValueTileSize.large);
      expect(tile.highlighted, isTrue);
    });
  });
}
