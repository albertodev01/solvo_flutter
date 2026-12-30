import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_button_showcase}
/// A showcase of the [SolvoButton] component in the Solvo UI design system.
/// {@endtemplate}
class SolvoButtonShowcase extends StatelessWidget {
  /// {@macro solvo_button_showcase}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        spacing: SolvoSpacing.s24,
        runSpacing: SolvoSpacing.s24,
        children: [
          SolvoButton(
            label: 'Primary',
            onPressed: () {},
          ),
          SolvoButton(
            label: 'Accent',
            onPressed: () {},
            variant: SolvoButtonVariant.accent,
          ),
          SolvoButton(
            label: 'Secondary',
            onPressed: () {},
            variant: SolvoButtonVariant.secondary,
          ),
          SolvoButton(
            label: 'Outline',
            onPressed: () {},
            variant: SolvoButtonVariant.outline,
          ),
          const SolvoButton(
            label: 'Disabled',
            onPressed: null,
          ),
        ],
      ),
    );
  }
}
