import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/input/input.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// Called when the user types [text] in [field].
typedef NonlinearFieldCallback = void Function(
  NonlinearField field,
  String text,
);

/// {@template nonlinear_form}
/// The equation, the method and what the method needs.
///
/// The fields start from the given texts, and then keep their own.
/// {@endtemplate}
class NonlinearForm extends StatefulWidget {
  /// {@macro nonlinear_form}
  const new({
    required this.texts,
    required this.method,
    required this.invalidFields,
    required this.onEdited,
    required this.onMethodSelected,
    required this.onSubmitted,
    super.key,
  });

  /// What the user typed in each field. Empty fields can be missing.
  final Map<NonlinearField, String> texts;

  /// How the root is found.
  final RootMethod method;

  /// The fields that show an error.
  final Set<NonlinearField> invalidFields;

  /// Called on every edit of a field.
  final NonlinearFieldCallback onEdited;

  /// Called with the tapped method.
  final ValueChanged<RootMethod> onMethodSelected;

  /// Called when the user asks for the root.
  final VoidCallback onSubmitted;

  @override
  State<NonlinearForm> createState() => _NonlinearFormState();
}

class _NonlinearFormState extends State<NonlinearForm> {
  /// There is one for every field, also for the second starting point when it
  /// is hidden: its text is still there after trying another method.
  late final Map<NonlinearField, TextEditingController> _controllers =
      Map.fromIterables(
        NonlinearField.values,
        NonlinearField.values.map(
          (field) => TextEditingController(text: widget.texts[field]),
        ),
      );

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final method = widget.method;
    final startLabels = method.startLabels(l10n);

    final firstStart = _FormField(
      field: NonlinearField.firstStart,
      label: startLabels.first,
      hintText: method.needsInterval ? '0' : '1',
      errorText: l10n.nonlinearInvalidNumber,
      controller: _controllers[NonlinearField.firstStart],
      form: widget,
    );
    final precision = [
      _FormField(
        field: NonlinearField.tolerance,
        label: l10n.nonlinearToleranceLabel,
        hintText: '1e-10',
        errorText: l10n.nonlinearInvalidTolerance,
        controller: _controllers[NonlinearField.tolerance],
        form: widget,
      ),
      _FormField(
        field: NonlinearField.maxSteps,
        label: l10n.nonlinearMaxStepsLabel,
        hintText: '50',
        errorText: l10n.nonlinearInvalidMaxSteps(
          maxStepsLimit,
        ),
        controller: _controllers[NonlinearField.maxSteps],
        form: widget,
      ),
    ];

    return SolvoSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SolvoSpacing.s16,
        children: [
          _FormField(
            field: NonlinearField.function,
            label: l10n.nonlinearEquationLabel,
            hintText: 'cos(x) - x',
            errorText: l10n.nonlinearInvalidFunction,
            prefix: 'f(x) =',
            suffix: '= 0',
            controller: _controllers[NonlinearField.function],
            form: widget,
          ),
          MethodSelector(
            selected: method,
            onSelected: widget.onMethodSelected,
          ),
          if (method.hasTwoStarts) ...[
            _FieldRow(
              children: [
                firstStart,
                _FormField(
                  field: NonlinearField.secondStart,
                  label: startLabels.last,
                  hintText: method.needsInterval ? '1' : '2',
                  errorText: l10n.nonlinearInvalidNumber,
                  controller: _controllers[NonlinearField.secondStart],
                  form: widget,
                ),
              ],
            ),
            _FieldRow(children: precision),
          ] else
            _FieldRow(children: [firstStart, ...precision]),
          SolvoButton(
            label: l10n.nonlinearSubmitAction,
            variant: SolvoButtonVariant.accent,
            onPressed: widget.onSubmitted,
          ),
        ],
      ),
    );
  }
}

/// Fields of the same width, side by side.
class _FieldRow extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SolvoSpacing.s8,
      children: children.map((child) => Expanded(child: child)).toList(),
    );
  }
}

/// One of the text fields of a [NonlinearForm].
class _FormField extends StatelessWidget {
  const new({
    required this.field,
    required this.label,
    required this.hintText,
    required this.errorText,
    required this.controller,
    required this.form,
    this.prefix,
    this.suffix,
  });

  final NonlinearField field;
  final String label;
  final String hintText;
  final String errorText;
  final String? prefix;
  final String? suffix;
  final TextEditingController? controller;
  final NonlinearForm form;

  @override
  Widget build(BuildContext context) {
    return SolvoTextField(
      label: label,
      hintText: hintText,
      prefix: prefix,
      suffix: suffix,
      errorText: form.invalidFields.contains(field)
          ? context.l10n.inputErrorOf(
              controller?.text ?? '',
              otherwise: errorText,
            )
          : null,
      controller: controller,
      textInputAction: TextInputAction.done,
      onChanged: (text) => form.onEdited(field, text),
      onSubmitted: (_) => form.onSubmitted(),
    );
  }
}
