import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_related}
/// The transpose and the inverse of the matrix, or why there is no inverse.
/// {@endtemplate}
class MatrixRelated extends StatelessWidget {
  /// {@macro matrix_related}
  const new({
    required this.analysis,
    super.key,
  });

  /// Everything the tool found out about the matrix.
  final MatrixAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final MatrixAnalysis(:transpose, :inverse) = analysis;

    return SolvoSectionCard(
      title: context.l10n.matrixRelatedTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: SolvoSpacing.s16,
        children: [
          MatrixFactors(factors: [transpose, ?inverse]),
          if (inverse == null)
            Text(
              context.l10n.matrixInverseMissing,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}
