import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';

void main() {
  group('WindowSize', () {
    test('changes at 600 and 1200 pixels', () {
      expect(WindowSize.fromWidth(599), WindowSize.compact);
      expect(WindowSize.fromWidth(600), WindowSize.medium);
      expect(WindowSize.fromWidth(1199), WindowSize.medium);
      expect(WindowSize.fromWidth(1200), WindowSize.expanded);
    });

    testWidgets('reads the width of the window', (tester) async {
      late WindowSize size;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(700, 400)),
          child: Builder(
            builder: (context) {
              size = WindowSize.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(size, WindowSize.medium);
    });
  });
}
