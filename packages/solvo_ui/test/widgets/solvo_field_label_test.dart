import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';
import 'package:solvo_ui/src/widgets/widgets.dart';

void main() {
  group('SolvoFieldLabel', () {
    testWidgets('looks like the label of a text field', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: const SolvoTheme().toThemeData(),
          home: const Scaffold(
            body: Column(
              children: [
                SolvoFieldLabel('Method'),
                SolvoTextField(label: 'Equation'),
              ],
            ),
          ),
        ),
      );

      final style = tester.widget<Text>(find.text('Method')).style;
      expect(style?.fontWeight, FontWeight.w800);
      expect(tester.widget<Text>(find.text('Equation')).style, style);
    });
  });
}
