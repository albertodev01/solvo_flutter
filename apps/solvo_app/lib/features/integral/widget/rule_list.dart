import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template rule_list}
/// Chooses the rule of the main result and compares what each one finds, on
/// phones and tablets.
/// {@endtemplate}
class RuleList extends StatelessWidget {
  /// {@macro rule_list}
  const new({
    required this.solution,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// The results, or null when there are none yet.
  final IntegralSolution? solution;

  /// The rule of the main result.
  final IntegrationRule selected;

  /// Called with the tapped rule.
  final ValueChanged<IntegrationRule> onSelected;

  @override
  Widget build(BuildContext context) {
    return SolvoSectionCard(
      title: context.l10n.integralRuleTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SolvoSpacing.s8,
        children: IntegrationRule.values
            .map(
              (rule) => _RuleTile(
                label: rule.label(context.l10n),
                value: solution?.valueOf(rule) ?? '',
                selected: rule == selected,
                onTap: () => onSelected(rule),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _RuleTile extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  static const _minHeight = 52.0;

  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: colors.background,
        shape: RoundedRectangleBorder(
          borderRadius: SolvoBorderRadius.r12,
          side: BorderSide(
            color: selected ? colors.accent : colors.background,
            width: SolvoSpacing.s2,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: SolvoBorderRadius.r12,
          focusColor: colors.accentMuted,
          child: Container(
            constraints: const BoxConstraints(minHeight: _minHeight),
            padding: const EdgeInsets.symmetric(
              horizontal: SolvoSpacing.s16,
              vertical: SolvoSpacing.s8,
            ),
            child: Row(
              spacing: SolvoSpacing.s8,
              children: [
                Text(
                  label,
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.textHeading,
                    fontSize: SolvoFontSizes.f15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      value,
                      style: textTheme.titleSmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
