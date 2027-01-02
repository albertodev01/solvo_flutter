import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template functions_card}
/// The functions of the plot next to the graph, on desktops.
/// {@endtemplate}
class FunctionsCard extends StatelessWidget {
  /// {@macro functions_card}
  const new({
    required this.list,
    required this.onAdded,
    super.key,
  });

  /// The [FunctionList].
  final Widget list;

  /// Called with the text of a new function; null when there is no room for it,
  /// which hides the field.
  final ValueChanged<String>? onAdded;

  @override
  Widget build(BuildContext context) {
    final onAdded = this.onAdded;

    return SolvoSectionCard(
      title: context.l10n.plotFunctionsTitle,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SolvoSpacing.s16,
          children: [
            list,
            if (onAdded != null) ...[
              const Divider(),
              FunctionAdder(onAdded: onAdded),
            ],
          ],
        ),
      ),
    );
  }
}
