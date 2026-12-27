import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';

void main() {
  group('GraphFrame', () {
    testWidgets('clips the graph and draws the border above it', (
      tester,
    ) async {
      await tester.pumpWidget(
        const TestMaterialApp(child: GraphFrame(child: Text('graph'))),
      );

      final container = tester.widget<Container>(find.byType(Container));
      final border = container.foregroundDecoration! as BoxDecoration;
      expect(find.text('graph'), findsOneWidget);
      expect(container.clipBehavior, Clip.antiAlias);
      expect(border.border, isNotNull);
    });
  });
}
