import 'package:flutter_svg/svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui/tokens/solvo_palette.dart';

void main() {
  const themes = [
    (suffix: '', theme: SolvoTheme()),
    (suffix: '_dark', theme: SolvoTheme.dark()),
  ];
  const galleryKey = Key('golden-gallery');

  Future<void> pumpGallery(
    WidgetTester tester,
    SolvoTheme theme,
    List<Widget> children,
  ) {
    return tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.toThemeData(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: galleryKey,
              child: ColoredBox(
                color: theme.colors.background,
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

  for (final (:suffix, :theme) in themes) {
    final mode = theme.brightness.name;

    group('SolvoButton', () {
      testWidgets(
        'every variant, with an icon and disabled ($mode)',
        (
          tester,
        ) async {
          await pumpGallery(tester, theme, [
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
            matchesGoldenFile('golden/solvo_button$suffix.png'),
          );
        },
      );
    });

    group('SolvoFeedback', () {
      testWidgets(
        'every variant, with and without a message ($mode)',
        (
          tester,
        ) async {
          await pumpGallery(tester, theme, [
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
            matchesGoldenFile('golden/solvo_feedback$suffix.png'),
          );
        },
      );
    });

    group('SolvoToggle', () {
      testWidgets('on, off and disabled ($mode)', (
        tester,
      ) async {
        await pumpGallery(tester, theme, [
          SolvoToggle(value: true, onChanged: (_) {}),
          SolvoToggle(value: false, onChanged: (_) {}),
          const SolvoToggle(value: true, onChanged: null),
          const SolvoToggle(value: false, onChanged: null),
        ]);

        await expectLater(
          find.byKey(galleryKey),
          matchesGoldenFile('golden/solvo_toggle$suffix.png'),
        );
      });
    });

    group('SolvoLoadingIndicator', () {
      testWidgets(
        'default and custom size and color ($mode)',
        (tester) async {
          await pumpGallery(tester, theme, [
            const SolvoLoadingIndicator(),
            const SolvoLoadingIndicator(size: 18),
            const SolvoLoadingIndicator(size: 64, color: SolvoPalette.sage400),
          ]);

          await expectLater(
            find.byKey(galleryKey),
            matchesGoldenFile('golden/solvo_loading_indicator$suffix.png'),
          );
        },
      );
    });

    group('SolvoIcons', () {
      testWidgets('every icon ($mode)', (tester) async {
        await pumpGallery(tester, theme, [
          Wrap(
            spacing: SolvoSpacing.s12,
            runSpacing: SolvoSpacing.s12,
            children: SolvoIcons.values
                .map((icon) => icon.toWidget(size: const Size.square(48)))
                .toList(),
          ),
        ]);

        for (final element in find.byType(SvgPicture).evaluate().toList()) {
          final picture = element.widget as SvgPicture;
          await tester.runAsync(() => picture.bytesLoader.loadBytes(element));
        }
        await tester.pumpAndSettle();

        await expectLater(
          find.byKey(galleryKey),
          matchesGoldenFile('golden/solvo_icons$suffix.png'),
        );
      });
    });

    group('SolvoTextField', () {
      testWidgets(
        'empty, filled, focused, with an error and disabled ($mode)',
        (
          tester,
        ) async {
          await pumpGallery(tester, theme, [
            const SolvoTextField(label: 'Empty', hintText: 'x^2 - 1'),
            SolvoTextField(
              label: 'Filled',
              prefix: 'f(x) =',
              suffix: '= 0',
              controller: TextEditingController(text: 'cos(x) - x'),
            ),
            SolvoTextField(
              label: 'Focused',
              controller: TextEditingController(text: '-5'),
            ),
            SolvoTextField(
              label: 'Error',
              errorText: 'Check the expression',
              controller: TextEditingController(text: '2 +'),
            ),
            SolvoTextField(
              label: 'Disabled',
              prefix: 'n =',
              enabled: false,
              controller: TextEditingController(text: '32'),
            ),
          ]);
          await tester.tap(find.byType(TextField).at(2));
          await tester.pumpAndSettle();

          await expectLater(
            find.byKey(galleryKey),
            matchesGoldenFile('golden/solvo_text_field$suffix.png'),
          );
        },
      );
    });

    group('SolvoCompactTextField', () {
      testWidgets(
        'empty, with values of every length and with an error ($mode)',
        (
          tester,
        ) async {
          await pumpGallery(tester, theme, [
            const Row(
              spacing: SolvoSpacing.s8,
              children: [
                Expanded(
                  child: SolvoCompactTextField(
                    label: 'Empty',
                    text: '',
                    hintText: '0',
                  ),
                ),
                Expanded(
                  child: SolvoCompactTextField(label: 'Short', text: '-1.25'),
                ),
                Expanded(
                  child: SolvoCompactTextField(label: 'Long', text: '1.5+2i'),
                ),
              ],
            ),
            Row(
              spacing: SolvoSpacing.s8,
              children: [
                const Expanded(
                  child: SolvoCompactTextField(
                    label: 'Longer',
                    text: '1.25+3.75i',
                  ),
                ),
                const Expanded(
                  child: SolvoCompactTextField(
                    label: 'Error',
                    text: '2+',
                    errorText: 'Not a valid value',
                  ),
                ),
                Expanded(
                  child: SolvoCompactTextField(
                    label: 'Background',
                    text: '5',
                    fillColor: theme.colors.surfaceFocused,
                  ),
                ),
              ],
            ),
          ]);

          await expectLater(
            find.byKey(galleryKey),
            matchesGoldenFile('golden/solvo_compact_text_field$suffix.png'),
          );
        },
      );
    });

    group('SolvoNote', () {
      testWidgets('at the start and in the middle ($mode)', (tester) async {
        await pumpGallery(tester, theme, const [
          SolvoNote('A = P · L · U, where P sorts the rows of the matrix.'),
          SizedBox(
            width: double.infinity,
            child: SolvoNote(
              'You can also type complex values, such as 3+2i.',
              textAlign: TextAlign.center,
            ),
          ),
        ]);

        await expectLater(
          find.byKey(galleryKey),
          matchesGoldenFile('golden/solvo_note$suffix.png'),
        );
      });
    });

    group('SolvoMatrixFrame', () {
      testWidgets('around dense fields ($mode)', (tester) async {
        await pumpGallery(tester, theme, [
          SolvoMatrixFrame(
            child: Row(
              spacing: SolvoSpacing.s8,
              children: [
                const Expanded(
                  child: SolvoTextField(
                    label: 'Empty',
                    showLabel: false,
                    hintText: '0',
                    textAlign: TextAlign.center,
                    dense: true,
                  ),
                ),
                Expanded(
                  child: SolvoTextField(
                    label: 'Filled',
                    showLabel: false,
                    textAlign: TextAlign.center,
                    dense: true,
                    controller: TextEditingController(text: '3+2i'),
                  ),
                ),
                Expanded(
                  child: SolvoTextField(
                    label: 'Error',
                    showLabel: false,
                    errorText: 'Not valid',
                    textAlign: TextAlign.center,
                    dense: true,
                    fontSize: 12,
                    controller: TextEditingController(text: '-1.25+0.5j'),
                  ),
                ),
              ],
            ),
          ),
        ]);

        await expectLater(
          find.byKey(galleryKey),
          matchesGoldenFile('golden/solvo_matrix_frame$suffix.png'),
        );
      });
    });

    group('SolvoSegmentedControl', () {
      testWidgets(
        'compact, expanded, scrollable and disabled ($mode)',
        (
          tester,
        ) async {
          const segments = [
            SolvoSegment(value: 0, label: 'Real'),
            SolvoSegment(value: 1, label: 'Complex'),
          ];
          const degrees = [
            SolvoSegment(value: 0, label: 'Linear'),
            SolvoSegment(value: 1, label: 'Quadratic'),
            SolvoSegment(value: 2, label: 'Cubic'),
            SolvoSegment(value: 3, label: 'Quartic'),
            SolvoSegment(value: 4, label: 'Any n'),
          ];

          await pumpGallery(tester, theme, [
            SolvoSegmentedControl(
              segments: segments,
              selected: 0,
              onChanged: (_) {},
            ),
            SolvoSegmentedControl(
              segments: segments,
              selected: 1,
              expanded: true,
              onChanged: (_) {},
            ),
            SolvoSegmentedControl(
              segments: degrees,
              selected: 2,
              onChanged: (_) {},
            ),
            const SolvoSegmentedControl(
              segments: segments,
              selected: 0,
              onChanged: null,
            ),
          ]);

          await expectLater(
            find.byKey(galleryKey),
            matchesGoldenFile('golden/solvo_segmented_control$suffix.png'),
          );
        },
      );
    });

    group('SolvoChip', () {
      testWidgets(
        'selected, not selected, action and disabled ($mode)',
        (
          tester,
        ) async {
          await pumpGallery(tester, theme, [
            SolvoChip(label: 'Selected', selected: true, onPressed: () {}),
            SolvoChip(label: 'Not selected', selected: false, onPressed: () {}),
            SolvoChip(label: 'Action', onPressed: () {}),
            const SolvoChip(
              label: 'Disabled',
              selected: false,
              onPressed: null,
            ),
          ]);

          await expectLater(
            find.byKey(galleryKey),
            matchesGoldenFile('golden/solvo_chip$suffix.png'),
          );
        },
      );
    });

    group('SolvoValueTile', () {
      testWidgets(
        'every size, highlighted and too long ($mode)',
        (
          tester,
        ) async {
          const tiles = [
            SolvoValueTile(label: 'small', value: '-2'),
            SolvoValueTile(
              label: 'medium',
              value: '-2',
              size: SolvoValueTileSize.medium,
            ),
            SolvoValueTile(
              label: 'large',
              value: '-2',
              size: SolvoValueTileSize.large,
            ),
            SolvoValueTile(
              label: 'highlighted',
              value: '0.7390851332',
              highlighted: true,
            ),
            SizedBox(
              width: 160,
              child: SolvoValueTile(
                label: 'too long',
                value: '-0.5 + 0.8660254i',
                size: SolvoValueTileSize.large,
              ),
            ),
          ];

          await pumpGallery(tester, theme, [
            const SolvoSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: SolvoSpacing.s12,
                children: tiles,
              ),
            ),
          ]);

          await expectLater(
            find.byKey(galleryKey),
            matchesGoldenFile('golden/solvo_value_tile$suffix.png'),
          );
        },
      );
    });

    group('SolvoSectionCard', () {
      testWidgets(
        'with a title, a trailing widget and neither ($mode)',
        (
          tester,
        ) async {
          await pumpGallery(tester, theme, [
            const SolvoSectionCard(title: 'Title', child: Text('Content')),
            SolvoSectionCard(
              title: 'Decompositions',
              trailing: SolvoChip(label: 'Trailing', onPressed: () {}),
              child: const Text('Content'),
            ),
            const SolvoSectionCard(child: Text('Content only')),
          ]);

          await expectLater(
            find.byKey(galleryKey),
            matchesGoldenFile('golden/solvo_section_card$suffix.png'),
          );
        },
      );
    });
  }
}
