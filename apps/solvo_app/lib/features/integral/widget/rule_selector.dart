import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template rule_selector}
/// Chooses the rule of the main result in a single row, on desktops.
/// {@endtemplate}
class RuleSelector extends StatelessWidget {
  /// {@macro rule_selector}
  const new({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// The rule of the main result.
  final IntegrationRule selected;

  /// Called with the tapped rule.
  final ValueChanged<IntegrationRule> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s4,
      children: [
        // The control below already announces it.
        ExcludeSemantics(
          child: Text(
            l10n.integralRuleTitle,
            style: context.textTheme.labelMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SolvoSegmentedControl<IntegrationRule>(
          segments: IntegrationRule.values
              .map(
                (rule) => SolvoSegment(value: rule, label: rule.label(l10n)),
              )
              .toList(),
          selected: selected,
          onChanged: onSelected,
          expanded: true,
          semanticsLabel: l10n.integralRuleTitle,
        ),
      ],
    );
  }
}
