import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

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

  /// {@macro integral_solution}
  final IntegralSolution solution;

  /// The rule of the main result.
  final IntegrationRule selected;

  TableRow _rowOf(BuildContext context, IntegrationRule rule) {
    final l10n = context.l10n;
    final isSelected = rule == selected;
    final label = rule.label(l10n);

    return TableRow(
      decoration: rule == IntegrationRule.values.last
          ? null
          : BoxDecoration(border: _lineBelow(context, 1)),
      children: [
        _Cell(
          isSelected ? l10n.integralSelectedRule(label) : label,
          emphasized: isSelected,
          alignment: AlignmentDirectional.centerStart,
        ),
        _Cell(solution.valueOf(rule), emphasized: isSelected),
        _Cell(solution.gapOf(rule, reference: selected)),
      ],
    );
  }

  static Border _lineBelow(BuildContext context, double width) {
    return Border(
      bottom: BorderSide(color: context.colors.border, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(4),
        1: FlexColumnWidth(3),
        2: FlexColumnWidth(3),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(
            border: _lineBelow(context, SolvoSpacing.s2),
          ),
          children: [
            _Cell(
              l10n.integralRuleTitle,
              isHeader: true,
              alignment: AlignmentDirectional.centerStart,
            ),
            _Cell(l10n.integralResultHeader, isHeader: true),
            _Cell(
              l10n.integralGapHeader(selected.label(l10n)),
              isHeader: true,
            ),
          ],
        ),
        ...IntegrationRule.values.map((rule) => _rowOf(context, rule)),
      ],
    );
  }
}

/// One line of text, which shrinks when it is wider than its column.
class _Cell extends StatelessWidget {
  const new(
    this.text, {
    this.isHeader = false,
    this.emphasized = false,
    this.alignment = AlignmentDirectional.centerEnd,
  });

  final String text;
  final bool isHeader;
  final bool emphasized;
  final AlignmentDirectional alignment;

  @override
  Widget build(BuildContext context) {
    final strong = isHeader || emphasized;

    return Padding(
      padding: const EdgeInsets.all(SolvoSpacing.s8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: Text(
          text,
          style: context.textTheme.titleSmall?.copyWith(
            color: emphasized ? context.colors.textHeading : null,
            fontSize: isHeader ? 12 : 15,
            fontWeight: strong ? FontWeight.w800 : FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
