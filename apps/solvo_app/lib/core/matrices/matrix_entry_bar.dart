import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/matrices/matrix_position.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_entry_bar}
/// Edits one cell of the matrix on phones, above the keyboard.
///
/// It has the symbols that numeric keyboards don't have, and arrows to move
/// through the cells row by row.
/// {@endtemplate}
class MatrixEntryBar extends StatefulWidget {
  /// {@macro matrix_entry_bar}
  const new({
    required this.cells,
    required this.position,
    required this.label,
    required this.text,
    required this.onEdited,
    required this.onSelected,
    required this.onDone,
    super.key,
  });

  /// All the cells, in the order the arrows follow.
  final List<MatrixPosition> cells;

  /// The cell to edit.
  final MatrixPosition position;

  /// The name of the cell.
  final String label;

  /// What the cell contains.
  final String text;

  /// Called with the new text of the cell on every edit.
  final ValueChanged<String> onEdited;

  /// Called with the cell the user moves to.
  final ValueChanged<MatrixPosition> onSelected;

  /// Called when the user stops editing.
  final VoidCallback onDone;

  @override
  State<MatrixEntryBar> createState() => _MatrixEntryBarState();
}

class _MatrixEntryBarState extends State<MatrixEntryBar> {
  static const _symbols = ['i', '+', '-', '/', 'π'];

  late final _controller = TextEditingController(text: widget.text);
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _selectAll();

    // `autofocus` does nothing while another field has the focus.
    _focusNode.requestFocus();
  }

  @override
  void didUpdateWidget(MatrixEntryBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.position != oldWidget.position) {
      _controller.text = widget.text;
      _selectAll();
      _focusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Selects the whole text, so that typing replaces it.
  void _selectAll() {
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  /// Writes [symbol] at the cursor, or in place of the selected text.
  void _insert(String symbol) {
    final TextEditingValue(:text, :selection) = _controller.value;
    final TextSelection(:start, :end) = selection;

    _controller.value = TextEditingValue(
      text: text.replaceRange(start, end, symbol),
      selection: TextSelection.collapsed(offset: start + symbol.length),
    );
    widget.onEdited(_controller.text);
  }

  /// Moves by [step] cells, from the last one to the first and back.
  void _move(int step) {
    final MatrixEntryBar(:cells, :position) = widget;
    final index = cells.indexOf(position) + step;

    widget.onSelected(cells[index % cells.length]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    // Tapping the bar must not close the keyboard.
    return TextFieldTapRegion(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(
            top: BorderSide(color: colors.border, width: SolvoSpacing.s2),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SolvoSpacing.s16,
            vertical: SolvoSpacing.s12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: SolvoSpacing.s8,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: SolvoSpacing.s8,
                children: [
                  Expanded(
                    child: SolvoTextField(
                      label: widget.label,
                      controller: _controller,
                      focusNode: _focusNode,
                      hintText: '0',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.done,
                      onChanged: widget.onEdited,
                      onSubmitted: (_) => widget.onDone(),
                    ),
                  ),
                  _BarKey(
                    label: l10n.matrixPreviousCellAction,
                    onPressed: () => _move(-1),
                    child: const Icon(Icons.chevron_left_rounded),
                  ),
                  _BarKey(
                    label: l10n.matrixNextCellAction,
                    onPressed: () => _move(1),
                    child: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              Row(
                spacing: SolvoSpacing.s4,
                children: [
                  ..._symbols.map((symbol) {
                    return Expanded(
                      child: _BarKey(
                        label: symbol,
                        onPressed: () => _insert(symbol),
                        child: Text(symbol),
                      ),
                    );
                  }),
                  Expanded(
                    flex: 2,
                    child: _BarKey(
                      label: l10n.matrixDoneAction,
                      onPressed: widget.onDone,
                      child: Text(l10n.matrixDoneAction),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarKey extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    required this.child,
  });

  static const _size = 48.0;

  final String label;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        color: colors.surfaceMuted,
        borderRadius: SolvoBorderRadius.r12,
        clipBehavior: Clip.antiAlias,
        textStyle: context.textTheme.titleMedium?.copyWith(
          color: colors.textHeading,
          fontWeight: FontWeight.w800,
        ),
        child: InkWell(
          canRequestFocus: false,
          onTap: onPressed,
          child: SizedBox(
            width: _size,
            height: _size,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(color: colors.textHeading),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
