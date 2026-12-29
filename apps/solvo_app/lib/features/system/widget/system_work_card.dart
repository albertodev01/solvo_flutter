import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template system_work_card}
/// How the method got to the solution: the matrices of the direct methods, or
/// the steps of the iterative ones.
/// {@endtemplate}
class SystemWorkCard extends StatelessWidget {
  /// {@macro system_work_card}
  const new({
    required this.solution,
    required this.layout,
    super.key,
  });

  /// The solution, or null when there is none.
  final SystemSolution? solution;

  /// {@macro system_work_layout}
  final SystemWorkLayout layout;

  static String _titleOf(AppLocalizations l10n, SystemMethod? method) {
    return switch (method) {
      SystemMethod.gauss => l10n.systemEliminationTitle,
      SystemMethod.lu => l10n.systemLuFactorsTitle,
      SystemMethod.cholesky => l10n.systemCholeskyFactorsTitle,
      _ => l10n.systemStepsLabel,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SolvoSectionCard(
      title: _titleOf(l10n, solution?.method),
      child: switch (solution?.work) {
        null => EmptyResult(message: l10n.systemWorkEmptyMessage),
        final DirectWork work => _DirectContent(
          work: work,
          fillsHeight: layout == SystemWorkLayout.besideSolution,
        ),
        final IterativeWork work => _IterativeContent(
          steps: work.steps,
          layout: layout,
        ),
      },
    );
  }
}

/// {@template system_work_layout}
/// How tall a [SystemWorkCard] is.
/// {@endtemplate}
enum SystemWorkLayout {
  /// As tall as the card with the solution, which is beside it. A long list of
  /// steps scrolls.
  besideSolution,

  /// As tall as its content, but a long list of steps scrolls.
  belowSolution,

  /// As tall as its content, also with many steps: on phones, a list that
  /// scrolls inside a page that scrolls is hard to use.
  phone,
}

class _DirectContent extends StatelessWidget {
  const new({
    required this.work,
    required this.fillsHeight,
  });

  final DirectWork work;
  final bool fillsHeight;

  String _titleOf(AppLocalizations l10n) {
    final DirectWork(:formula, :rowOrder) = work;
    if (formula == null) {
      return l10n.systemBackSubstitutionTitle;
    }

    return rowOrder == null ? formula : l10n.systemRowOrder(formula, rowOrder);
  }

  @override
  Widget build(BuildContext context) {
    final factors = MatrixFactors(factors: work.factors);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s16,
      children: [
        if (fillsHeight) Expanded(child: factors) else factors,
        _Panel(
          padding: const EdgeInsets.symmetric(
            horizontal: SolvoSpacing.s16,
            vertical: SolvoSpacing.s12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SolvoSpacing.s4,
            children: [
              SolvoFieldLabel(_titleOf(context.l10n)),
              ...work.lines.map(
                (line) => Text(
                  line,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: context.colors.textHeading,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IterativeContent extends StatelessWidget {
  const new({
    required this.steps,
    required this.layout,
  });

  /// The smallest height of the table when it is beside the solution.
  static const _minHeight = 260.0;

  /// The largest height of the table when nothing else limits it.
  static const _maxHeight = 320.0;

  final List<IterationStep> steps;
  final SystemWorkLayout layout;

  @override
  Widget build(BuildContext context) {
    final table = _Panel(
      padding: const EdgeInsets.fromLTRB(
        SolvoSpacing.s8,
        SolvoSpacing.s4,
        SolvoSpacing.s8,
        SolvoSpacing.s8,
      ),
      child: StepTable(
        steps: steps,
        scrollable: layout != SystemWorkLayout.phone,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s16,
      children: [
        switch (layout) {
          SystemWorkLayout.besideSolution => Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minHeight),
              // A positioned child doesn't count for the height of the row:
              // otherwise, the card would grow with the number of steps.
              child: Stack(children: [Positioned.fill(child: table)]),
            ),
          ),
          SystemWorkLayout.belowSolution => ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: _maxHeight),
            child: table,
          ),
          SystemWorkLayout.phone => table,
        },
        Text(
          context.l10n.systemStepsNote,
          style: context.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// The background of a part of the card.
class _Panel extends StatelessWidget {
  const new({
    required this.padding,
    required this.child,
  });

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: SolvoBorderRadius.r12,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
