import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_icons_showcase}
/// A showcase of the [SolvoIcons] in the Solvo UI design system.
/// {@endtemplate}
class SolvoIconsShowcase extends StatelessWidget {
  /// {@macro solvo_icons_showcase}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        spacing: SolvoSpacing.s24,
        runSpacing: SolvoSpacing.s24,
        children: SolvoIcons.values
            .map((icon) => _NamedIcon(icon: icon))
            .toList(),
      ),
    );
  }
}

class _NamedIcon extends StatelessWidget {
  const new({required this.icon});

  final SolvoIcons icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: SolvoSpacing.s8,
      children: [
        icon.toWidget(
          size: const Size.square(SolvoSpacing.s40),
          color: context.colors.textHeading,
        ),
        Text(icon.name),
      ],
    );
  }
}
