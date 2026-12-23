import 'package:material_ui/material_ui.dart';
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
  var _isNight = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: SolvoSpacing.s24,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: SolvoSpacing.s8,
            children: [
              SolvoToggle(
                value: _soundEnabled,
                onChanged: (value) => setState(() => _soundEnabled = value),
              ),
              const Text('Label'),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: SolvoSpacing.s8,
            children: [
              SolvoToggle(
                value: _isNight,
                onChanged: (value) => setState(() => _isNight = value),
                offIcon: Icons.light_mode,
                onIcon: Icons.dark_mode,
                semanticsLabel: 'Night',
              ),
              const Text('Custom icons'),
            ],
          ),
        ],
      ),
    );
  }
}
