import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui/tokens/solvo_palette.dart';

// Kept at the root of test/ so golden paths resolve the same way whether the
// file runs alone or through solvo_test_optimizer's single entry point.

void main() {
  const colors = SolvoColors.light();
  const galleryKey = Key('golden-gallery');

  // Animations are disabled so every widget is captured in its final frame
  // and the spinning loading indicator stays still.
  Future<void> pumpGallery(
    WidgetTester tester,
    List<Widget> children,
  ) {
    return tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: const SolvoTheme().toThemeData(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: galleryKey,
              child: ColoredBox(
                color: colors.background,
                child: Padding(
                  padding: const EdgeInsets.all(SolvoSpacing.s16),
                  child: SizedBox(
                    width: 360,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: SolvoSpacing.s12,
                      children: children,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('SolvoButton', () {
    testWidgets('every variant, with an icon and disabled', (tester) async {
      await pumpGallery(tester, [
        for (final variant in SolvoButtonVariant.values)
          SolvoButton(
            label: variant.name,
            variant: variant,
            onPressed: () {},
          ),
        SolvoButton(
          label: 'Icon',
          icon: Icons.play_arrow_rounded,
          onPressed: () {},
        ),
        const SolvoButton(label: 'Disabled', onPressed: null),
      ]);

      await expectLater(
        find.byKey(galleryKey),
        matchesGoldenFile('golden/solvo_button.png'),
      );
    });
  });

  group('SolvoFeedback', () {
    testWidgets('every variant, with and without a message', (tester) async {
      await pumpGallery(tester, [
        for (final variant in SolvoFeedbackVariant.values)
          SolvoFeedback(
            variant: variant,
            title: variant.name,
            message: 'Details',
          ),
        const SolvoFeedback(
          variant: SolvoFeedbackVariant.success,
          title: 'Title only',
        ),
      ]);

      await expectLater(
        find.byKey(galleryKey),
        matchesGoldenFile('golden/solvo_feedback.png'),
      );
    });
  });

  group('SolvoToggle', () {
    testWidgets('on, off and disabled', (tester) async {
      await pumpGallery(tester, [
        SolvoToggle(value: true, onChanged: (_) {}),
        SolvoToggle(value: false, onChanged: (_) {}),
        const SolvoToggle(value: true, onChanged: null),
        const SolvoToggle(value: false, onChanged: null),
      ]);

      await expectLater(
        find.byKey(galleryKey),
        matchesGoldenFile('golden/solvo_toggle.png'),
      );
    });
  });

  group('SolvoLoadingIndicator', () {
    testWidgets('default and custom size and color', (tester) async {
      await pumpGallery(tester, [
        const SolvoLoadingIndicator(),
        const SolvoLoadingIndicator(size: 18),
        const SolvoLoadingIndicator(size: 64, color: SolvoPalette.sage400),
      ]);

      await expectLater(
        find.byKey(galleryKey),
        matchesGoldenFile('golden/solvo_loading_indicator.png'),
      );
    });
  });
}
