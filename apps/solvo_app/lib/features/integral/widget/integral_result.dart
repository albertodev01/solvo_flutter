import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/result/result.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template integral_result}
/// The value of the integral according to the selected rule, with a warning
/// when it may be wrong.
///
/// Before the first calculation, it says what to do.
/// {@endtemplate}
class IntegralResult extends StatelessWidget {
  /// {@macro integral_result}
  const new({
    required this.solution,
    required this.rule,
    this.size = SolvoValueTileSize.medium,
    super.key,
  });

  /// The results, or null when there are none yet.
  final IntegralSolution? solution;

  /// The rule of the main result.
  final IntegrationRule rule;

  /// {@macro solvo_value_tile_size}
  final SolvoValueTileSize size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final solution = this.solution;

    if (solution == null) {
      return EmptyResult(message: l10n.integralEmptyMessage, size: size);
    }

    final integral = solution.integral;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s12,
      children: [
        SolvoValueTile(
          label: l10n.integralResultLabel(
            integral.functionLabel,
            integral.lowerLabel,
            integral.upperLabel,
          ),
          value: solution.resultOf(rule),
          size: size,
          highlighted: true,
        ),
        if (!solution.isReliableFor(rule))
          SolvoFeedback(
            variant: SolvoFeedbackVariant.warning,
            title: l10n.integralInaccurateTitle,
            message: solution.isReliableFor(IntegrationRule.adaptive)
                ? l10n.integralInaccurateRuleMessage
                : l10n.integralInaccurateMessage,
          ),
      ],
    );
  }
}
