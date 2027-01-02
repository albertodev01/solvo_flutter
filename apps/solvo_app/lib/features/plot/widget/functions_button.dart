/// @docImport 'package:solvo_app/features/plot/plot.dart';
library;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template functions_button}
/// Opens the [FunctionsPanel] on phones and tablets, and shows how many
/// functions it has.
/// {@endtemplate}
class FunctionsButton extends StatelessWidget {
  /// {@macro functions_button}
  const new({
    required this.count,
    required this.onPressed,
    super.key,
  });

  /// How many functions the plot has, including those without a curve.
  final int count;

  /// Called when the user wants to add or change the functions.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEmpty = count == 0;

    return SolvoButton(
      label: isEmpty ? l10n.plotAddAction : l10n.plotFunctionsAction(count),
      icon: isEmpty ? Icons.add : null,
      variant: SolvoButtonVariant.accent,
      onPressed: onPressed,
    );
  }
}
