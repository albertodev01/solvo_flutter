/// @docImport 'package:solvo_app/core/matrices/matrix_entry_bar.dart';
library;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/input/input.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_cell_button}
/// A cell of the matrix on phones, where a field would be too small to type
/// in: tapping it opens the [MatrixEntryBar].
///
/// While it is selected, it scrolls itself into view when the keyboard opens.
/// {@endtemplate}
class MatrixCellButton extends StatefulWidget {
  /// {@macro matrix_cell_button}
  const new({
    required this.label,
    required this.text,
    required this.isSelected,
    required this.isInvalid,
    required this.onPressed,
    this.fillColor,
    super.key,
  });

  /// The name of the cell, for screen readers.
  final String label;

  /// What the user typed so far.
  final String text;

  /// Whether the user is editing this cell.
  final bool isSelected;

  /// Whether the text couldn't be read.
  final bool isInvalid;

  /// Called when the cell is tapped.
  final VoidCallback onPressed;

  /// The background while the cell isn't selected. When null, it is the one of
  /// the text fields.
  final Color? fillColor;

  @override
  State<MatrixCellButton> createState() => _MatrixCellButtonState();
}

class _MatrixCellButtonState extends State<MatrixCellButton>
    with WidgetsBindingObserver {
  static const _height = 48.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(MatrixCellButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isSelected) {
      _reveal();
    }
  }

  @override
  void didChangeMetrics() => _reveal();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Scrolls to this cell, if it is selected, once the page has its new size.
  void _reveal() {
    if (!widget.isSelected) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Scrollable.ensureVisible(context, alignment: 0.5);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final MatrixCellButton(:text, :isSelected, :isInvalid) = widget;
    final l10n = context.l10n;
    final colors = context.colors;
    final borderColor = switch ((isInvalid, isSelected)) {
      (true, _) => colors.error,
      (_, true) => colors.accent,
      _ => colors.border,
    };

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: widget.label,
      value: text.isEmpty ? '0' : text,
      hint: isInvalid
          ? l10n.inputErrorOf(text, otherwise: l10n.matrixInvalidCell)
          : null,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: Material(
        color: isSelected
            ? colors.surfaceFocused
            : widget.fillColor ?? colors.background,
        shape: RoundedRectangleBorder(
          borderRadius: SolvoBorderRadius.r12,
          side: BorderSide(color: borderColor, width: SolvoSpacing.s2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onPressed,
          child: SizedBox(
            height: _height,
            child: Padding(
              padding: const EdgeInsets.all(SolvoSpacing.s4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  text.isEmpty ? '0' : text,
                  maxLines: 1,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: text.isEmpty
                        ? colors.textSecondary
                        : colors.textHeading,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
