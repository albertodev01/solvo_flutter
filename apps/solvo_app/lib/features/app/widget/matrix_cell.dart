import 'package:flutter/widgets.dart';
import 'package:solvo_app/features/app/app.dart';

/// {@template matrix_cell}
/// A value of a matrix typed by the user, in a [MatrixGrid].
///
/// It is a text field or, on phones, a button that opens a [MatrixEntryBar].
/// {@endtemplate}
class MatrixCell extends StatelessWidget {
  /// {@macro matrix_cell}
  const new({
    required this.label,
    required this.text,
    required this.isSelected,
    required this.isInvalid,
    required this.onEdited,
    required this.onSelected,
    required this.onSubmitted,
    this.fillColor,
    super.key,
  });

  /// The name of the cell, for screen readers.
  final String label;

  /// What the user typed so far.
  final String text;

  /// Whether the cell is the one in the [MatrixEntryBar].
  final bool isSelected;

  /// Whether the text couldn't be read.
  final bool isInvalid;

  /// Called with the new text on every edit in the cell.
  final ValueChanged<String> onEdited;

  /// Called when the cell is tapped, on phones.
  ///
  /// When null, the user types directly in the cell.
  final VoidCallback? onSelected;

  /// Called when the user confirms from the keyboard.
  final VoidCallback onSubmitted;

  /// The background, or null for the one of all the other fields.
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;

    if (onSelected == null) {
      return MatrixCellField(
        label: label,
        text: text,
        isInvalid: isInvalid,
        onEdited: onEdited,
        onSubmitted: onSubmitted,
        fillColor: fillColor,
      );
    }

    return MatrixCellButton(
      label: label,
      text: text,
      isSelected: isSelected,
      isInvalid: isInvalid,
      onPressed: onSelected,
      fillColor: fillColor,
    );
  }
}
