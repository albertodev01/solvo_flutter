import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_colors.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';
import 'package:solvo_ui/src/widgets/solvo_feedback.dart';

void main() {
  const colors = SolvoColors.light();

  Future<void> pumpFeedback(WidgetTester tester, SolvoFeedback feedback) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: Scaffold(body: feedback),
      ),
    );
  }

  group('SolvoFeedback', () {
    testWidgets('shows the title and the message', (tester) async {
      await pumpFeedback(
        tester,
        const SolvoFeedback(
          variant: SolvoFeedbackVariant.success,
          title: 'History saved',
          message: 'Your calculations are stored on this device.',
        ),
      );

      expect(find.text('History saved'), findsOneWidget);
      expect(
        find.text('Your calculations are stored on this device.'),
        findsOneWidget,
      );
    });

    testWidgets('shows only the title when there is no message', (
      tester,
    ) async {
      await pumpFeedback(
        tester,
        const SolvoFeedback(
          variant: SolvoFeedbackVariant.warning,
          title: 'Not reliable',
        ),
      );

      expect(find.byType(Text), findsOneWidget);
    });

    group('variants', () {
      final expectations = {
        SolvoFeedbackVariant.success: (
          colors.successContainer,
          colors.onSuccessContainer,
          Icons.check_rounded,
        ),
        SolvoFeedbackVariant.warning: (
          colors.warningContainer,
          colors.onWarningContainer,
          Icons.priority_high_rounded,
        ),
        SolvoFeedbackVariant.error: (
          colors.errorContainer,
          colors.onErrorContainer,
          Icons.close_rounded,
        ),
      };

      for (final MapEntry(key: variant, value: (container, text, icon))
          in expectations.entries) {
        testWidgets('${variant.name} uses its colors and icon', (tester) async {
          await pumpFeedback(
            tester,
            SolvoFeedback(variant: variant, title: 'Title'),
          );
          final banner = tester.widget<DecoratedBox>(
            find
                .descendant(
                  of: find.byType(SolvoFeedback),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          );

          expect((banner.decoration as BoxDecoration).color, container);
          expect(tester.widget<Text>(find.text('Title')).style?.color, text);
          expect(find.byIcon(icon), findsOneWidget);
        });
      }
    });

    testWidgets('is announced to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpFeedback(
        tester,
        const SolvoFeedback(
          variant: SolvoFeedbackVariant.error,
          title: 'No solution',
        ),
      );

      expect(
        tester.getSemantics(find.text('No solution')),
        isSemantics(isLiveRegion: true, label: 'No solution'),
      );

      handle.dispose();
    });
  });
}
