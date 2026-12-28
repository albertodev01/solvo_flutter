import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_app/l10n/l10n.dart';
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
        ...solution.roots.map((root) => _RootTile(root: root)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: SolvoSpacing.s8),
          child: Divider(
            height: SolvoSpacing.s2,
            thickness: SolvoSpacing.s2,
            color: context.colors.border,
          ),
        ),
        EqualHeightGrid(
          columns: 2,
          gap: SolvoSpacing.s8,
          children: [
            _PropertyTile(
              label: l10n.polynomialRootsLabel,
              value: rootCounts.join(', '),
            ),
            _PropertyTile(
              label: l10n.polynomialDiscriminantLabel,
              value: solution.discriminant ?? l10n.polynomialNotDefined,
            ),
          ],
        ),
        _PropertyTile(
          label: l10n.polynomialFactorsLabel,
          value: solution.factors,
        ),
        _PropertyTile(
          label: l10n.polynomialDerivativeLabel,
          value: solution.derivative,
        ),
      ],
    );
  }
}

/// The background of the tiles.
class _Tile extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  /// The style of the values.
  static TextStyle? valueStyleOf(BuildContext context) {
    return context.textTheme.titleMedium?.copyWith(
      color: context.colors.textHeading,
      fontSize: 18,
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.background,
          borderRadius: SolvoBorderRadius.r12,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SolvoSpacing.s16,
            vertical: SolvoSpacing.s12,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A root on one line, which shrinks when it is too long.
class _RootTile extends StatelessWidget {
  const new({required this.root});

  final PolynomialRoot root;

  @override
  Widget build(BuildContext context) {
    return _Tile(
      child: Row(
        spacing: SolvoSpacing.s12,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                root.text,
                maxLines: 1,
                style: _Tile.valueStyleOf(context),
              ),
            ),
          ),
          if (root.multiplicity > 1)
            _MultiplicityPill(text: root.multiplicityText),
        ],
      ),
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
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// A property with its name, on as many lines as it needs.
class _PropertyTile extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return _Tile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: SolvoSpacing.s4,
        children: [
          SolvoFieldLabel(label),
          Text(value, style: _Tile.valueStyleOf(context)),
        ],
      ),
    );
  }
}
