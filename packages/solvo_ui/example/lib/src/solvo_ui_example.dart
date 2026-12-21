import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui_example/src/widgets/solvo_button_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_feedback_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_loading_indicator_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_toggle_showcase.dart';
import 'package:solvo_ui_example/src/widgets/solvo_tokens_showcase.dart';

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
  late final Map<Text, Widget> tabs = {
    const Text('Tokens'): const SolvoTokensShowcase(),
    const Text('SolvoButton'): const SolvoButtonShowcase(),
    const Text('SolvoFeedback'): const SolvoFeedbackShowcase(),
    const Text('SolvoLoadingIndicator'): const SolvoLoadingIndicatorShowcase(),
    const Text('SolvoToggle'): const SolvoToggleShowcase(),
  };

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

    return MaterialApp(
      title: 'Solvo UI - DS Showcase',
      theme: const SolvoTheme().toThemeData(),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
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
      ),
    );
  }
}
