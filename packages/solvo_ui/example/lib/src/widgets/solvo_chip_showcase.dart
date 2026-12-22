import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_chip_showcase}
/// A showcase of the [SolvoChip] component in the Solvo UI design system.
/// {@endtemplate}
class SolvoChipShowcase extends StatefulWidget {
  /// {@macro solvo_chip_showcase}
  const new({super.key});

  @override
  State<SolvoChipShowcase> createState() => _SolvoChipShowcaseState();
}

class _SolvoChipShowcaseState extends State<SolvoChipShowcase> {
  static const _methods = ['Newton', 'Secant', 'Brent'];

  String _selected = _methods.first;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        spacing: SolvoSpacing.s8,
        runSpacing: SolvoSpacing.s8,
        children: [
          ..._methods.map(
            (method) => SolvoChip(
              label: method,
              selected: method == _selected,
              onPressed: () => setState(() => _selected = method),
            ),
          ),
          const SolvoChip(
            label: 'Unavailable',
            selected: false,
            onPressed: null,
          ),
        ],
      ),
    );
  }
}
