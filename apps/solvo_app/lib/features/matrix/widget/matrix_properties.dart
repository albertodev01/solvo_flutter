import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_properties}
/// The properties of the matrix, with its eigenvalues and its characteristic
/// polynomial.
/// {@endtemplate}
class MatrixProperties extends StatelessWidget {
  /// {@macro matrix_properties}
  const new({
    required this.analysis,
    super.key,
  });

  /// The results, or null when there are none yet.
  final MatrixAnalysis? analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final analysis = this.analysis;

    if (analysis == null) {
      return SolvoSectionCard(
        title: l10n.matrixPropertiesTitle,
        child: SolvoValueTile(
          label: l10n.matrixEmptyMessage,
          value: '—',
          size: SolvoValueTileSize.medium,
          highlighted: true,
        ),
      );
    }

    final isCompact = WindowSize.of(context) == WindowSize.compact;
    final columns = isCompact ? 2 : 3;
    String answer({required bool value}) {
      return value ? l10n.matrixYes : l10n.matrixNo;
    }

    final tiles = {
      l10n.matrixDeterminant: analysis.determinant,
      l10n.matrixRank: analysis.rank,
      l10n.matrixTrace: analysis.trace,
      if (analysis.isComplex)
        l10n.matrixHermitian: answer(value: analysis.isSymmetric)
      else
        l10n.matrixSymmetric: answer(value: analysis.isSymmetric),
      l10n.matrixDiagonal: answer(value: analysis.isDiagonal),
      l10n.matrixInvertible: answer(value: analysis.isInvertible),
    };

    return SolvoSectionCard(
      title: l10n.matrixPropertiesTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: SolvoSpacing.s16,
        children: [
          EqualHeightGrid(
            columns: columns,
            gap: SolvoSpacing.s8,
            children: tiles.entries.map(
              (entry) {
                return SolvoValueTile(
                  label: entry.key,
                  value: entry.value,
                  size: isCompact
                      ? SolvoValueTileSize.small
                      : SolvoValueTileSize.medium,
                );
              },
            ).toList(),
          ),
          Semantics(
            header: true,
            child: Text(
              l10n.matrixEigenvaluesTitle,
              style: context.textTheme.titleLarge,
            ),
          ),
          EqualHeightGrid(
            // Complex eigenvalues are too long for narrower tiles.
            columns: 2,
            gap: SolvoSpacing.s8,
            children: analysis.eigenvalues
                .map((value) => _EigenvalueTile(value: value))
                .toList(),
          ),
          Divider(
            height: SolvoSpacing.s2,
            thickness: SolvoSpacing.s2,
            color: context.colors.border,
          ),
          _Polynomial(polynomial: analysis.characteristicPolynomial),
        ],
      ),
    );
  }
}

/// An eigenvalue on one line, which shrinks when it is too long.
///
/// It has no symbol, to leave as much room as possible to complex values.
class _EigenvalueTile extends StatelessWidget {
  const new({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: SolvoBorderRadius.r12,
      ),
      child: Padding(
        padding: const EdgeInsets.all(SolvoSpacing.s12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            maxLines: 1,
            style: context.textTheme.titleMedium?.copyWith(
              color: context.colors.textHeading,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

/// The characteristic polynomial, on as many lines as it needs.
class _Polynomial extends StatelessWidget {
  const new({required this.polynomial});

  final String polynomial;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: SolvoSpacing.s4,
        children: [
          Text(
            context.l10n.matrixCharacteristicPolynomial,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            polynomial,
            style: textTheme.titleMedium?.copyWith(
              color: context.colors.textHeading,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
