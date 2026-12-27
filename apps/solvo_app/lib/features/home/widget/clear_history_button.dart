import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template clear_history_button}
/// Deletes the history, after asking for confirmation because there is no way
/// to get it back.
/// {@endtemplate}
class ClearHistoryButton extends StatelessWidget {
  /// {@macro clear_history_button}
  const new({
    required this.onCleared,
    super.key,
  });

  /// Called when the user confirms.
  final VoidCallback onCleared;

  Future<void> _confirm(BuildContext context) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _ClearHistoryDialog(),
    );

    if (context.mounted && (isConfirmed ?? false)) {
      onCleared();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SolvoButton(
      label: context.l10n.homeHistoryClearAction,
      variant: SolvoButtonVariant.outline,
      onPressed: () => _confirm(context),
    );
  }
}

/// Closes with true when the user confirms.
class _ClearHistoryDialog extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      scrollable: true,
      title: Text(l10n.homeHistoryClearTitle),
      content: Text(l10n.homeHistoryClearMessage),
      actionsOverflowButtonSpacing: SolvoSpacing.s8,
      actions: [
        SolvoButton(
          label: l10n.homeHistoryClearCancel,
          variant: SolvoButtonVariant.outline,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        SolvoButton(
          label: l10n.homeHistoryClearConfirm,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
