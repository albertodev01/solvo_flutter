import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_cell_field}
/// A cell of the matrix where the user can type, on tablets and desktops.
/// {@endtemplate}
class MatrixCellField extends StatefulWidget {
  /// {@macro matrix_cell_field}
  const new({
    required this.label,
    required this.text,
    required this.isInvalid,
    required this.onEdited,
    required this.onSubmitted,
    this.fillColor,
    super.key,
  });

  /// The name of the cell, for screen readers.
  final String label;

  /// What the user typed so far.
  final String text;

  /// Whether the text couldn't be read.
  final bool isInvalid;

  /// Called with the new text on every edit.
  final ValueChanged<String> onEdited;

  /// Called when the user confirms from the keyboard.
  final VoidCallback onSubmitted;

  /// The background while the user isn't typing in the cell. When null, it is
  /// the one of the other text fields.
  final Color? fillColor;

  @override
  State<MatrixCellField> createState() => _MatrixCellFieldState();
}

class _MatrixCellFieldState extends State<MatrixCellField> {
  late final _controller = TextEditingController(
    text: widget.text,
  );

  /// A size that fits texts of the current length in the narrowest cells.
  /// Longer ones scroll.
  double get _fontSize => switch (widget.text.length) {
    <= 4 => 18,
    <= 7 => 15,
    _ => 12,
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SolvoTextField(
      label: widget.label,
      showLabel: false,
      controller: _controller,
      hintText: '0',
      errorText: widget.isInvalid ? context.l10n.matrixInvalidCell : null,
      textAlign: TextAlign.center,
      textInputAction: TextInputAction.done,
      dense: true,
      fontSize: _fontSize,
      fillColor: widget.fillColor,
      onChanged: widget.onEdited,
      onSubmitted: (_) => widget.onSubmitted(),
    );
  }
}
