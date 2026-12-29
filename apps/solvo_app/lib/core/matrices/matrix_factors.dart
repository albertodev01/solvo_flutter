import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_factors}
/// Calculated matrices, side by side where there is room.
/// {@endtemplate}
class MatrixFactors extends StatelessWidget {
  /// {@macro matrix_factors}
  const new({
    required this.factors,
    super.key,
  });

  /// The matrices to show.
  final List<MatrixFactor> factors;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: SolvoBorderRadius.r12,
      ),
      child: Padding(
        padding: const EdgeInsets.all(SolvoSpacing.s16),
        child: Wrap(
          alignment: WrapAlignment.center,
          runAlignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: SolvoSpacing.s24,
          runSpacing: SolvoSpacing.s16,
          children: factors
              .map((factor) => _FactorView(factor: factor))
              .toList(),
        ),
      ),
    );
  }
}

/// A matrix after its name, which is above it on phones.
class _FactorView extends StatelessWidget {
  const new({required this.factor});

  final MatrixFactor factor;

  @override
  Widget build(BuildContext context) {
    final isCompact = WindowSize.of(context) == WindowSize.compact;
    final MatrixFactor(:name, :texts, :isAugmented) = factor;
    final lineIndex = isAugmented ? texts.first.length - 1 : null;
    final tableRows = texts.map((row) {
      final values = row.map<Widget>((value) => _Value(value: value)).toList();
      if (lineIndex != null) {
        values.insert(lineIndex, const _Line());
      }
      return TableRow(children: values);
    });

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.l10n.matrixFactorLabel(name),
      child: Flex(
        direction: isCompact ? Axis.vertical : Axis.horizontal,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: isCompact
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        spacing: isCompact ? SolvoSpacing.s4 : SolvoSpacing.s12,
        children: [
          if (!isAugmented)
            ExcludeSemantics(
              child: Text(
                '$name =',
                style: context.textTheme.titleMedium?.copyWith(
                  color: context.colors.textHeading,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SolvoMatrixFrame(
                child: Table(
                  defaultColumnWidth: const IntrinsicColumnWidth(),
                  columnWidths: {
                    ?lineIndex: const FixedColumnWidth(_Line.width),
                  },
                  children: tableRows.toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The part of the line before the last column that belongs to one row.
class _Line extends StatelessWidget {
  const new();

  /// The width with the space on both sides.
  static const double width = SolvoSpacing.s2 + 2 * SolvoSpacing.s4;

  @override
  Widget build(BuildContext context) {
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.fill,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SolvoSpacing.s4),
        child: ColoredBox(color: context.colors.textSecondary),
      ),
    );
  }
}

/// One of the values of a calculated matrix.
class _Value extends StatelessWidget {
  const new({required this.value});

  static const _minWidth = 32.0;

  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.all(SolvoSpacing.s4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: _minWidth),
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: context.textTheme.titleSmall?.copyWith(
            // Zeros are lighter, so the shape of the matrix stands out.
            color: value == '0' ? colors.textPrimary : colors.textHeading,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
