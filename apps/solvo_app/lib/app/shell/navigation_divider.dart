import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template navigation_divider}
/// The line that separates the destinations from what is above and below them.
/// {@endtemplate}
class NavigationDivider extends StatelessWidget {
  /// {@macro navigation_divider}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: SolvoSpacing.s16),
      child: Divider(height: 1),
    );
  }
}
