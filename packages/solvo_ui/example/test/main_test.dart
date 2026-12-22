import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_ui_example/main.dart' as app;
import 'package:solvo_ui_example/src/solvo_ui_example.dart';

void main() {
  group('main', () {
    testWidgets('runs the showcase app', (tester) async {
      app.main();
      await tester.pump();

      expect(find.byType(SolvoUiExample), findsOneWidget);
    });
  });
}
