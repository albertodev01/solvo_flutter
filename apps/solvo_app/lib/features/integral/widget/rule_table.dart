import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/result/result.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template rule_table}
/// Compares what every rule finds with the result of the selected one, on
/// desktops.
/// {@endtemplate}
class RuleTable extends StatelessWidget {
  /// {@macro rule_table}
  const new({
    required this.solution,
    required this.selected,
    super.key,
  });

  /// The value of the integral according to every rule.
  final IntegralSolution solution;

  /// The rule of the main result.
  final IntegrationRule selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ResultTable(
      columnFlexes: const [4, 3, 3],
      headers: [
        l10n.integralRuleTitle,
        l10n.integralResultHeader,
        l10n.integralGapHeader(selected.label(l10n)),
      ],
      rows: IntegrationRule.values.map((rule) {
        final isSelected = rule == selected;
        final label = rule.label(l10n);

        return [
          (
            text: isSelected ? l10n.integralSelectedRule(label) : label,
            emphasized: isSelected,
          ),
          (text: solution.valueOf(rule), emphasized: isSelected),
          (
            text: solution.gapOf(rule, reference: selected),
            emphasized: false,
          ),
        ];
      }).toList(),
    );
  }
}
