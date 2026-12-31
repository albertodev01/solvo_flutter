import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/input/input.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// Called when the user types [text] in [field].
typedef SystemFieldCallback = void Function(SystemField field, String text);

/// Called when the user types [text] as the starting value of the unknown at
/// [index].
typedef SystemStartCallback = void Function(int index, String text);

/// {@template system_method_form}
/// The method, what it needs and why it failed, above the button that solves
/// the system.
/// {@endtemplate}
class SystemMethodForm extends StatelessWidget {
  /// {@macro system_method_form}
  const new({
    required this.size,
    required this.method,
    required this.texts,
    required this.starts,
    required this.invalidFields,
    required this.invalidStarts,
    required this.failure,
    required this.fillsHeight,
    required this.onMethodSelected,
    required this.onFieldEdited,
    required this.onStartEdited,
    required this.onSubmitted,
    super.key,
  });

  /// The number of unknowns.
  final int size;

  /// How the system is solved.
  final SystemMethod method;

  /// What the user typed in each of the settings.
  final Map<SystemField, String> texts;

  /// What the user typed as the starting value of each unknown.
  final Map<int, String> starts;

  /// The settings that show an error.
  final Set<SystemField> invalidFields;

  /// The unknowns whose starting value shows an error.
  final Set<int> invalidStarts;

  /// Why there isn't a solution to show.
  ///
  /// It is null when the method didn't fail.
  final SystemFailure? failure;

  /// Whether the card is as tall as the one beside it, instead of depending on
  /// the settings.
  ///
  /// They then scroll when they don't fit, while the button is always visible.
  final bool fillsHeight;

  /// Called with the tapped method.
  final ValueChanged<SystemMethod> onMethodSelected;

  /// Called on every edit of a setting.
  final SystemFieldCallback onFieldEdited;

  /// Called on every edit of a starting value.
  final SystemStartCallback onStartEdited;

  /// Called when the user asks for the solution.
  final VoidCallback onSubmitted;

  /// The smallest height of the settings when they can scroll: enough for the
  /// methods and an error.
  static const _minHeight = 244.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = _Settings(form: this);

    return SolvoSectionCard(
      title: l10n.systemMethodTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: SolvoSpacing.s16,
        children: [
          if (fillsHeight)
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _minHeight),
                // A positioned child doesn't count for the height of the row:
                // otherwise, the card would grow with the settings.
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ScrollPanel(
                          child: Padding(
                            // Leaves the scrollbar outside of the fields.
                            padding: EdgeInsetsDirectional.only(
                              end: method.isIterative ? SolvoSpacing.s12 : 0,
                            ),
                            child: settings,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            settings,
          const SectionDivider(),
          SolvoButton(
            label: l10n.systemSubmitAction,
            variant: SolvoButtonVariant.accent,
            onPressed: onSubmitted,
          ),
        ],
      ),
    );
  }
}

/// Everything above the button.
class _Settings extends StatelessWidget {
  const new({required this.form});

  final SystemMethodForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = form.failure;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: SolvoSpacing.s16,
      children: [
        _MethodGroup(
          label: l10n.systemDirectLabel,
          isIterative: false,
          selected: form.method,
          onSelected: form.onMethodSelected,
        ),
        _MethodGroup(
          label: l10n.systemIterativeLabel,
          isIterative: true,
          selected: form.method,
          onSelected: form.onMethodSelected,
        ),
        if (failure != null) _FailureMessage(failure: failure),
        if (form.method.isIterative) ...[
          _Fields(
            hasRelaxation: form.method.hasRelaxation,
            texts: form.texts,
            invalidFields: form.invalidFields,
            onEdited: form.onFieldEdited,
            onSubmitted: form.onSubmitted,
          ),
          _Starts(
            size: form.size,
            starts: form.starts,
            invalidStarts: form.invalidStarts,
            onEdited: form.onStartEdited,
            onSubmitted: form.onSubmitted,
          ),
        ],
      ],
    );
  }
}

/// The direct methods, or the iterative ones.
class _MethodGroup extends StatelessWidget {
  const new({
    required this.label,
    required this.isIterative,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool isIterative;
  final SystemMethod selected;
  final ValueChanged<SystemMethod> onSelected;

  @override
  Widget build(BuildContext context) {
    final methods = SystemMethod.values.where(
      (method) => method.isIterative == isIterative,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: SolvoSpacing.s8,
      children: [
        SolvoFieldLabel(label),
        Wrap(
          spacing: SolvoSpacing.s8,
          runSpacing: SolvoSpacing.s8,
          children: methods.map((method) {
            return SolvoChip(
              label: method.label,
              selected: method == selected,
              onPressed: () => onSelected(method),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// Why the method failed. It scrolls itself into view when it appears, because
/// the user may have scrolled down to the last settings.
class _FailureMessage extends StatefulWidget {
  const new({required this.failure});

  final SystemFailure failure;

  @override
  State<_FailureMessage> createState() => _FailureMessageState();
}

class _FailureMessageState extends State<_FailureMessage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SolvoFeedback(
      variant: SolvoFeedbackVariant.error,
      title: widget.failure.title(l10n),
      message: widget.failure.message(l10n),
    );
  }
}

/// The numbers that an iterative method needs.
class _Fields extends StatelessWidget {
  const new({
    required this.hasRelaxation,
    required this.texts,
    required this.invalidFields,
    required this.onEdited,
    required this.onSubmitted,
  });

  final bool hasRelaxation;
  final Map<SystemField, String> texts;
  final Set<SystemField> invalidFields;
  final SystemFieldCallback onEdited;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // Each field keeps its own text: without the keys, the texts would move to
    // the wrong fields when the relaxation appears or disappears.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SolvoSpacing.s8,
      children: [
        if (hasRelaxation)
          Expanded(
            key: const ValueKey(SystemField.relaxation),
            child: _FormField(
              label: l10n.systemRelaxationLabel,
              hintText: '1.1',
              errorText: l10n.systemInvalidRelaxation,
              initialText: texts[SystemField.relaxation] ?? '',
              isInvalid: invalidFields.contains(SystemField.relaxation),
              onChanged: (text) => onEdited(SystemField.relaxation, text),
              onSubmitted: onSubmitted,
            ),
          ),
        Expanded(
          key: const ValueKey(SystemField.tolerance),
          child: _FormField(
            label: l10n.systemToleranceLabel,
            hintText: '1e-10',
            errorText: l10n.systemInvalidTolerance,
            initialText: texts[SystemField.tolerance] ?? '',
            isInvalid: invalidFields.contains(SystemField.tolerance),
            onChanged: (text) => onEdited(SystemField.tolerance, text),
            onSubmitted: onSubmitted,
          ),
        ),
        Expanded(
          key: const ValueKey(SystemField.maxSteps),
          child: _FormField(
            label: l10n.systemMaxStepsLabel,
            hintText: '50',
            errorText: l10n.systemInvalidMaxSteps(maxStepsLimit),
            initialText: texts[SystemField.maxSteps] ?? '',
            isInvalid: invalidFields.contains(SystemField.maxSteps),
            onChanged: (text) => onEdited(SystemField.maxSteps, text),
            onSubmitted: onSubmitted,
          ),
        ),
      ],
    );
  }
}

/// The field of one of the settings, which starts from the [initialText] and
/// then keeps its own.
class _FormField extends StatefulWidget {
  const new({
    required this.label,
    required this.hintText,
    required this.errorText,
    required this.initialText,
    required this.isInvalid,
    required this.onChanged,
    required this.onSubmitted,
  });

  final String label;
  final String hintText;

  /// The error to show when the field [isInvalid], unless there is a more
  /// specific one for its text.
  final String errorText;

  final String initialText;
  final bool isInvalid;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  State<_FormField> createState() => _FormFieldState();
}

class _FormFieldState extends State<_FormField> {
  late final _controller = TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SolvoTextField(
      label: widget.label,
      hintText: widget.hintText,
      errorText: widget.isInvalid
          ? context.l10n.inputErrorOf(
              _controller.text,
              otherwise: widget.errorText,
            )
          : null,
      controller: _controller,
      textInputAction: TextInputAction.done,
      onChanged: widget.onChanged,
      onSubmitted: (_) => widget.onSubmitted(),
    );
  }
}

/// The value of each unknown before the first step.
class _Starts extends StatelessWidget {
  const new({
    required this.size,
    required this.starts,
    required this.invalidStarts,
    required this.onEdited,
    required this.onSubmitted,
  });

  final int size;
  final Map<int, String> starts;
  final Set<int> invalidStarts;
  final SystemStartCallback onEdited;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: SolvoSpacing.s4,
      children: [
        SolvoFieldLabel(l10n.systemStartsLabel),
        Row(
          spacing: SolvoSpacing.s8,
          children: List.generate(size, (index) {
            final text = starts[index] ?? '';

            return Expanded(
              child: SolvoCompactTextField(
                label: l10n.systemStartLabel(formatUnknown(index)),
                text: text,
                showLabel: false,
                isNarrow: true,
                hintText: '0',
                errorText: invalidStarts.contains(index)
                    ? l10n.inputErrorOf(
                        text,
                        otherwise: l10n.matrixInvalidCell,
                      )
                    : null,
                onChanged: (text) => onEdited(index, text),
                onSubmitted: (_) => onSubmitted(),
              ),
            );
          }),
        ),
      ],
    );
  }
}
