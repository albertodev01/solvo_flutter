import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_button_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_chip_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_compact_text_field_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_feedback_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_icons_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_loading_indicator_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_matrix_frame_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_note_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_section_card_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_segmented_control_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_text_field_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_toggle_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_tokens_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_value_tile_showcase.dart';

/// {@template solvo_ui_example}
/// The home page of the Solvo UI design system showcase application.
/// {@endtemplate}
class SolvoUiExample extends StatefulWidget {
  /// {@macro solvo_ui_example}
  const new({super.key});

  @override
  State<SolvoUiExample> createState() => _SolvoUiExampleState();
}

class _SolvoUiExampleState extends State<SolvoUiExample> {
  final themeMode = ValueNotifier<ThemeMode>(ThemeMode.light);

  late final Map<Text, Widget> tabs = {
    const Text('Tokens'): const SolvoTokensShowcase(),
    const Text('SolvoButton'): const SolvoButtonShowcase(),
    const Text('SolvoChip'): const SolvoChipShowcase(),
    const Text('SolvoCompactTextField'): const SolvoCompactTextFieldShowcase(),
    const Text('SolvoFeedback'): const SolvoFeedbackShowcase(),
    const Text('SolvoIcons'): const SolvoIconsShowcase(),
    const Text('SolvoLoadingIndicator'): const SolvoLoadingIndicatorShowcase(),
    const Text('SolvoMatrixFrame'): const SolvoMatrixFrameShowcase(),
    const Text('SolvoNote'): const SolvoNoteShowcase(),
    const Text('SolvoSectionCard'): const SolvoSectionCardShowcase(),
    const Text('SolvoSegmentedControl'): const SolvoSegmentedControlShowcase(),
    const Text('SolvoTextField'): const SolvoTextFieldShowcase(),
    const Text('SolvoToggle'): const SolvoToggleShowcase(),
    const Text('SolvoValueTile'): const SolvoValueTileShowcase(),
  };

  @override
  void dispose() {
    themeMode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabHeaders = tabs.keys.map(
      (widget) {
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SolvoSpacing.s12,
            vertical: SolvoSpacing.s8,
          ),
          child: widget,
        );
      },
    );
    final tabContents = tabs.values.map(
      (widget) {
        return Padding(
          padding: const EdgeInsets.all(
            SolvoSpacing.s12,
          ),
          child: widget,
        );
      },
    );

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, value, child) {
        return MaterialApp(
          title: 'Solvo UI - DS Showcase',
          theme: const SolvoTheme().toThemeData(),
          darkTheme: const SolvoTheme.dark().toThemeData(),
          themeMode: value,
          debugShowCheckedModeBanner: false,
          home: child,
        );
      },
      child: Scaffold(
        body: DefaultTabController(
          length: tabs.length,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: tabHeaders.toList(),
              ),
              Expanded(
                child: TabBarView(
                  children: tabContents.toList(),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: _DarkModeToggle(
          themeMode: themeMode,
        ),
      ),
    );
  }
}

class _DarkModeToggle extends StatelessWidget {
  const new({
    required this.themeMode,
  });

  final ValueNotifier<ThemeMode> themeMode;

  void _toggleThemeMode() {
    if (themeMode.value == ThemeMode.dark) {
      themeMode.value = ThemeMode.light;
    } else {
      themeMode.value = ThemeMode.dark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: _toggleThemeMode,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeMode,
        builder: (context, value, _) {
          return AnimatedCrossFade(
            duration: SolvoDurations.fast,
            firstChild: const Icon(Icons.dark_mode),
            secondChild: const Icon(Icons.light_mode),
            crossFadeState: value == ThemeMode.dark
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
          );
        },
      ),
    );
  }
}
