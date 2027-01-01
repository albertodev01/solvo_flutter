import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/result/result.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template polynomial_result}
/// The roots of the equation and, below them, its properties.
///
/// Before the first calculation, it says what to do.
/// {@endtemplate}
class PolynomialResult extends StatelessWidget {
  /// {@macro polynomial_result}
  const new({
    required this.solution,
    required this.hasFailed,
    required this.fillsHeight,
    super.key,
  });

  /// The result, or null when there is none.
  final PolynomialSolution? solution;

  /// Whether the equation can't be solved.
  final bool hasFailed;

  /// Whether the card is as tall as the one beside it, instead of depending on
  /// the number of roots.
  ///
  /// The content is then in the middle, and scrolls when it doesn't fit.
  final bool fillsHeight;

  /// The smallest height of the content when it can scroll: enough for the
  /// two roots of a quadratic equation and the properties.
  static const _minHeight = 376.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final solution = this.solution;

    final Widget content;
    if (solution != null) {
      content = _Solution(solution: solution);
    } else if (hasFailed) {
      content = SolvoFeedback(
        variant: SolvoFeedbackVariant.warning,
        title: l10n.polynomialFailedTitle,
        message: l10n.polynomialFailedMessage,
      );
    } else {
      content = EmptyResult(message: l10n.polynomialEmptyMessage);
    }

    return SolvoSectionCard(
      child: fillsHeight
          ? ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minHeight),
              // A positioned child doesn't count for the height of the row:
              // otherwise, the card would grow with the number of roots.
              child: Stack(
                children: [
                  Positioned.fill(
                    // Another equation starts again from the first root.
                    child: Center(
                      child: ScrollPanel(
                        key: ValueKey(solution),
                        // Fills the width also when the content is narrow.
                        child: SizedBox(
                          width: double.infinity,
                          child: content,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : content,
    );
  }
}

class _Solution extends StatelessWidget {
  const new({required this.solution});

  final PolynomialSolution solution;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final PolynomialSolution(:realCount, :complexCount) = solution;
    final rootCounts = [
      if (realCount > 0) l10n.polynomialRealCount(realCount),
      if (complexCount > 0) l10n.polynomialComplexCount(complexCount),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s8,
      children: [
        ...solution.roots.map(
          (root) => ResultTile(
            text: root.text,
            trailing: root.multiplicity > 1
                ? _MultiplicityPill(text: root.multiplicityText)
                : null,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: SolvoSpacing.s8),
          child: SectionDivider(),
        ),
        EqualHeightGrid(
          columns: 2,
          gap: SolvoSpacing.s8,
          children: [
            PropertyTile(
              label: l10n.polynomialRootsLabel,
              value: rootCounts.join(', '),
            ),
            PropertyTile(
              label: l10n.polynomialDiscriminantLabel,
              value: solution.discriminantText ?? l10n.polynomialNotDefined,
            ),
          ],
        ),
        PropertyTile(
          label: l10n.polynomialFactorsLabel,
          value: solution.factorsText,
        ),
        PropertyTile(
          label: l10n.polynomialDerivativeLabel,
          value: solution.derivativeText,
        ),
      ],
    );
  }
}

/// How many times a root appears.
class _MultiplicityPill extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.surfaceMuted,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SolvoSpacing.s8,
          vertical: SolvoSpacing.s2,
        ),
        child: Text(
          text,
          style: context.textTheme.labelMedium?.copyWith(
            color: colors.textHeading,
            fontSize: SolvoFontSizes.f13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
