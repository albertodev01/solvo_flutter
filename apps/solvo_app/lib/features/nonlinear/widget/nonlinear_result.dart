import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/result/result.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template nonlinear_result}
/// The root with how the method found it, or why there isn't one.
///
/// Before the first calculation, it says what to do.
/// {@endtemplate}
class NonlinearResult extends StatelessWidget {
  /// {@macro nonlinear_result}
  const new({
    required this.solution,
    super.key,
  });

  /// The result, or null when there is none yet.
  final NonlinearSolution? solution;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final solution = this.solution;

    if (solution == null) {
      return EmptyResult(message: l10n.nonlinearEmptyMessage);
    }

    final failure = solution.failure;
    if (failure != null) {
      return SolvoFeedback(
        variant: SolvoFeedbackVariant.warning,
        title: failure.title(l10n),
        message: failure.message(l10n),
      );
    }

    return EqualHeightGrid(
      columns: 2,
      gap: SolvoSpacing.s8,
      children: [
        SolvoValueTile(
          label: l10n.nonlinearRootLabel,
          value: solution.rootText,
          highlighted: true,
        ),
        SolvoValueTile(
          label: l10n.nonlinearStepsLabel,
          value: '${solution.steps}',
        ),
        SolvoValueTile(
          label: l10n.nonlinearConvergenceLabel,
          value: solution.convergenceText,
        ),
        SolvoValueTile(
          label: l10n.nonlinearEfficiencyLabel,
          value: solution.efficiencyText,
        ),
      ],
    );
  }
}
