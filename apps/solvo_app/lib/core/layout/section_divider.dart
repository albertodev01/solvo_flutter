import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template section_divider}
/// The line between two parts of a card.
/// {@endtemplate}
class SectionDivider extends StatelessWidget {
  /// {@macro section_divider}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: SolvoSpacing.s2,
      thickness: SolvoSpacing.s2,
      color: context.colors.border,
    );
  }
}
