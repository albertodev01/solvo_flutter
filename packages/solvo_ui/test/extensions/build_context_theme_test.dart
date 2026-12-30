import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/extensions/build_context_theme.dart';
import 'package:solvo_ui/src/theme/solvo_colors.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';

void main() {
  Future<BuildContext> pumpContext(WidgetTester tester, ThemeData theme) async {
    late BuildContext captured;

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) {
            captured = context;

            return const SizedBox.shrink();
          },
        ),
      ),
    );

    return captured;
  }

  group('SolvoThemeContext', () {
    testWidgets('colors reads the SolvoColors extension', (tester) async {
      final context = await pumpContext(
        tester,
        const SolvoTheme().toThemeData(),
      );

      expect(context.colors, const SolvoColors.light());
    });

    testWidgets('colors throws when the theme has no SolvoColors', (
      tester,
    ) async {
      final context = await pumpContext(tester, ThemeData());

      expect(() => context.colors, throwsStateError);
    });

    testWidgets('theme shortcuts match Theme.of', (tester) async {
      final context = await pumpContext(
        tester,
        const SolvoTheme().toThemeData(),
      );
      final theme = Theme.of(context);

      expect(context.colorScheme, same(theme.colorScheme));
      expect(context.textTheme, same(theme.textTheme));
    });
  });
}
