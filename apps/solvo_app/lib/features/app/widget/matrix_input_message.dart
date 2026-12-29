import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_input_message}
/// Says what the user can type in a matrix or, when some of the cells are not
/// valid, how to fix them.
/// {@endtemplate}
class MatrixInputMessage extends StatelessWidget {
  /// {@macro matrix_input_message}
  const new({
    required this.hasInvalidCells,
    required this.hasButtons,
    super.key,
  });

  /// Whether some of the cells couldn't be read.
  final bool hasInvalidCells;

  /// Whether the user taps a cell to edit it, as on phones, instead of typing
  /// in it.
  final bool hasButtons;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (hasInvalidCells) {
      return SolvoFeedback(
        variant: SolvoFeedbackVariant.error,
        title: l10n.matrixInvalidTitle,
        message: l10n.matrixInvalidMessage,
      );
    }

    return Text(
      hasButtons ? l10n.matrixTapHint : l10n.matrixInputHint,
      textAlign: TextAlign.center,
      style: context.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
