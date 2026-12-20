import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_toggle_showcase}
/// A showcase of the [SolvoToggle] component in the Solvo UI design system.
/// {@endtemplate}
class SolvoToggleShowcase extends StatefulWidget {
  /// {@macro solvo_toggle_showcase}
  const new({super.key});

  @override
  State<SolvoToggleShowcase> createState() => _SolvoToggleShowcaseState();
}

class _SolvoToggleShowcaseState extends State<SolvoToggleShowcase> {
  var _soundEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: SolvoSpacing.s12,
        children: [
          SolvoToggle(
            value: _soundEnabled,
            onChanged: (value) => setState(() => _soundEnabled = value),
            semanticsLabel: 'Sound effects',
          ),
          const Text('Sound effects'),
        ],
      ),
    );
  }
}
