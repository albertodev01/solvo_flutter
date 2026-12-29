import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/result/result.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template system_solution_card}
/// The value of each unknown and, below them, the properties of the system.
///
/// Before the first calculation, it says what to do.
/// {@endtemplate}
class SystemSolutionCard extends StatelessWidget {
  /// {@macro system_solution_card}
  const new({
    required this.solution,
    super.key,
  });

  /// The solution, or null when there is none.
  final SystemSolution? solution;

  /// The properties that depend on the kind of method, and then the others.
  List<({String label, String value})> _propertiesOf(
    AppLocalizations l10n,
    SystemSolution solution,
  ) {
    return [
      ...switch (solution.work) {
        DirectWork() => [
          (label: l10n.systemSolutionsLabel, value: l10n.systemOneSolution),
          (label: l10n.matrixRank, value: '${solution.rank}'),
        ],
        IterativeWork(:final stepCount, :final isDominant) => [
          (label: l10n.systemStepsLabel, value: '$stepCount'),
          (
            label: l10n.systemDominantLabel,
            value: isDominant ? l10n.matrixYes : l10n.matrixNo,
          ),
        ],
      },
      (label: l10n.matrixDeterminant, value: solution.determinantText),
      (label: l10n.systemResidualLabel, value: solution.residualText),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final solution = this.solution;

    return SolvoSectionCard(
      title: l10n.systemSolutionTitle,
      child: solution == null
          ? EmptyResult(message: l10n.systemEmptyMessage)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: SolvoSpacing.s8,
              children: [
                ...solution.texts.map((text) => ResultTile(text: text)),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: SolvoSpacing.s8),
                  child: SectionDivider(),
                ),
                EqualHeightGrid(
                  columns: 2,
                  gap: SolvoSpacing.s8,
                  children: _propertiesOf(l10n, solution).map((property) {
                    return PropertyTile(
                      label: property.label,
                      value: property.value,
                    );
                  }).toList(),
                ),
              ],
            ),
    );
  }
}
