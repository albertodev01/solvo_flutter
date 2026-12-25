import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template function_adder}
/// A field for a new function, with the button that adds it to the plot.
/// {@endtemplate}
class FunctionAdder extends StatefulWidget {
  /// {@macro function_adder}
  const new({
    required this.onAdded,
    super.key,
  });

  /// Called with the text of the new function, which is never empty.
  final ValueChanged<String> onAdded;

  @override
  State<FunctionAdder> createState() => _FunctionAdderState();
}

class _FunctionAdderState extends State<FunctionAdder> {
  final _controller = TextEditingController();

  void _add() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }

    widget.onAdded(text);
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s8,
      children: [
        SolvoTextField(
          label: l10n.plotNewFunctionLabel,
          showLabel: false,
          prefix: 'y =',
          hintText: l10n.plotNewFunctionHint,
          controller: _controller,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _add(),
        ),
        ListenableBuilder(
          listenable: _controller,
          builder: (_, _) => SolvoButton(
            label: l10n.plotAddAction,
            icon: Icons.add,
            variant: SolvoButtonVariant.accent,
            onPressed: _controller.text.trim().isEmpty ? null : _add,
          ),
        ),
      ],
    );
  }
}
