import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_decompositions}
/// The factors of the selected decomposition, or why the matrix doesn't have
/// it, with a control to choose another one.
/// {@endtemplate}
class MatrixDecompositions extends StatefulWidget {
  /// {@macro matrix_decompositions}
  const new({
    required this.analysis,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Everything the tool found out about the matrix.
  final MatrixAnalysis analysis;

  /// The decomposition on screen.
  final Decomposition selected;

  /// Called with the tapped decomposition.
  final ValueChanged<Decomposition> onSelected;

  @override
  State<MatrixDecompositions> createState() => _MatrixDecompositionsState();
}

class _MatrixDecompositionsState extends State<MatrixDecompositions> {
  late final List<SolvoSegment<Decomposition>> segments = Decomposition.values
      .map((value) {
        return SolvoSegment(value: value, label: value.label(context.l10n));
      })
      .toList();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final factors = widget.analysis.decompositions[widget.selected];
    final description = widget.selected.description(l10n, widget.analysis);

    return SolvoSectionCard(
      title: l10n.matrixDecompositionsTitle,
      trailing: SolvoSegmentedControl<Decomposition>(
        segments: segments,
        selected: widget.selected,
        onChanged: widget.onSelected,
        semanticsLabel: l10n.matrixDecompositionsTitle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: SolvoSpacing.s16,
        children: [
          if (factors != null) MatrixFactors(factors: factors),
          if (widget.selected == Decomposition.cholesky && factors == null)
            SolvoFeedback(
              variant: SolvoFeedbackVariant.warning,
              title: l10n.matrixCholeskyMissingTitle,
              message: description,
            )
          else
            Text(
              description,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}
