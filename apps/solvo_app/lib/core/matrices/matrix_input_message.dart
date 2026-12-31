import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/input/input.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_input_message}
/// Says what the user can type in a matrix or, when some of the cells are not
/// valid, how to fix them.
/// {@endtemplate}
class MatrixInputMessage extends StatelessWidget {
  /// {@macro matrix_input_message}
  const new({
    required this.invalidTexts,
    required this.hasButtons,
    super.key,
  });

  /// What the user typed in the cells that couldn't be read.
  final Iterable<String> invalidTexts;

  /// Whether the user taps a cell to edit it, as on phones, instead of typing
  /// in it.
  final bool hasButtons;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (invalidTexts.isNotEmpty) {
      return SolvoFeedback(
        variant: SolvoFeedbackVariant.error,
        title: l10n.matrixInvalidTitle,
        message: l10n.inputMessageOf(
          invalidTexts,
          otherwise: l10n.matrixInvalidMessage,
        ),
      );
    }

    return SolvoNote(
      hasButtons ? l10n.matrixTapHint : l10n.matrixInputHint,
      textAlign: TextAlign.center,
    );
  }
}
