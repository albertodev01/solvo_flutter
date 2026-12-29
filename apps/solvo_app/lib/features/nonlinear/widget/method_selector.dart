import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template method_selector}
/// Chooses the method that looks for the root, and says what it needs.
/// {@endtemplate}
class MethodSelector extends StatelessWidget {
  /// {@macro method_selector}
  const new({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// The current method.
  final RootMethod selected;

  /// Called with the tapped method.
  final ValueChanged<RootMethod> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s8,
      children: [
        SolvoFieldLabel(l10n.nonlinearMethodTitle),
        Wrap(
          spacing: SolvoSpacing.s8,
          runSpacing: SolvoSpacing.s8,
          children: RootMethod.values.map((method) {
            return SolvoChip(
              label: method.label(l10n),
              selected: method == selected,
              onPressed: () => onSelected(method),
            );
          }).toList(),
        ),
        Text(
          selected.hint(l10n),
          style: context.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
