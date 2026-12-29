import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';

void main() {
  const longText = '123456789.123456789 + 987654321.987654321i';

  Future<void> pumpTile(WidgetTester tester, Widget tile) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: Center(child: SizedBox(width: 200, child: tile)),
      ),
    );
  }

  group('ResultTile', () {
    testWidgets('has the text before the other widget', (tester) async {
      await pumpTile(
        tester,
        const ResultTile(text: 'x₁ = 2', trailing: Text('×2')),
      );

      expect(
        tester.getRect(find.text('x₁ = 2')).right,
        lessThan(tester.getRect(find.text('×2')).left),
      );
    });

    testWidgets('shrinks a long text to keep it on one line', (tester) async {
      await pumpTile(tester, const ResultTile(text: longText));

      final tile = tester.getRect(find.byType(ResultTile));
      final text = tester.getRect(find.text(longText));
      expect(text.left, greaterThan(tile.left));
      expect(text.right, lessThan(tile.right));
      expect(tester.widget<Text>(find.text(longText)).maxLines, 1);
    });
  });

  group('PropertyTile', () {
    testWidgets('has the value below its name', (tester) async {
      await pumpTile(tester, const PropertyTile(label: 'Rank', value: '3'));

      expect(
        tester.getRect(find.text('Rank')).bottom,
        lessThanOrEqualTo(tester.getRect(find.text('3')).top),
      );
    });

    testWidgets('grows with a long value', (tester) async {
      await pumpTile(tester, const PropertyTile(label: 'Rank', value: '3'));
      final height = tester.getSize(find.byType(PropertyTile)).height;

      await pumpTile(
        tester,
        const PropertyTile(label: 'Rank', value: longText),
      );

      expect(
        tester.getSize(find.byType(PropertyTile)).height,
        greaterThan(height),
      );
    });
  });
}
