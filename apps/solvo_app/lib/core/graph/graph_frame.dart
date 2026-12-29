import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template graph_frame}
/// The border with round corners around the graph of a tool.
/// {@endtemplate}
class GraphFrame extends StatelessWidget {
  /// {@macro graph_frame}
  const new({
    required this.child,
    super.key,
  });

  /// The graph.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(borderRadius: SolvoBorderRadius.r16),
      foregroundDecoration: BoxDecoration(
        borderRadius: SolvoBorderRadius.r16,
        border: Border.all(
          color: context.colors.border,
          width: SolvoSpacing.s2,
        ),
      ),
      child: child,
    );
  }
}
