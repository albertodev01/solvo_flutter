import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template function_list}
/// A [FunctionField] for each function of the plot, with a short message when
/// there are none or no more can be added.
/// {@endtemplate}
class FunctionList extends StatelessWidget {
  /// {@macro function_list}
  const new({
    required this.functions,
    required this.onChanged,
    required this.onVisibilityToggled,
    required this.onRemoved,
    super.key,
  });

  /// The functions of the plot.
  final List<PlotFunction> functions;

  /// Called with the [PlotFunction.id] and the new text on every edit.
  final void Function(int id, String text) onChanged;

  /// Called with the [PlotFunction.id] of the function to show or hide.
  final ValueChanged<int> onVisibilityToggled;

  /// Called with the [PlotFunction.id] of the function to remove.
  final ValueChanged<int> onRemoved;

  @override
  Widget build(BuildContext context) {
    if (functions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: SolvoSpacing.s8),
        child: Text(
          context.l10n.plotEmptyMessage,
          style: context.textTheme.bodyMedium,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s8,
      children: [
        ...functions.indexed.map((entry) {
          final (index, function) = entry;

          return FunctionField(
            key: ValueKey(function.id),
            function: function,
            number: index + 1,
            onChanged: (text) => onChanged(function.id, text),
            onVisibilityToggled: () => onVisibilityToggled(function.id),
            onRemoved: () => onRemoved(function.id),
          );
        }),
        if (functions.length >= PlotFunction.maxCount)
          Text(
            context.l10n.plotLimitMessage(PlotFunction.maxCount),
            style: context.textTheme.bodyMedium,
          ),
      ],
    );
  }
}
