import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_matrix_frame_showcase.dart';

void main() {
  group('SolvoMatrixFrameShowcase', () {
    testWidgets('shows a matrix with two rows and two columns', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: const SolvoTheme().toThemeData(),
          home: const Scaffold(body: SolvoMatrixFrameShowcase()),
        ),
      );

      expect(find.byType(SolvoMatrixFrame), findsOneWidget);
      expect(find.byType(SolvoTextField), findsNWidgets(4));
    });
  });
}
