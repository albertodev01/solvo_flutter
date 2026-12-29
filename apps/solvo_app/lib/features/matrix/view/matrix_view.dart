import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_view}
/// The page of the matrix analysis tool.
/// {@endtemplate}
class MatrixView extends StatelessWidget {
  /// {@macro matrix_view}
  const new({
    this.parameters = const {},
    super.key,
  });

  /// The matrix to start from, as written by [MatrixState.toParameters].
  ///
  /// They are only read when the page is created: to open another matrix, the
  /// page needs another key.
  final Map<String, String> parameters;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MatrixBloc>(
      create: (context) => MatrixBloc(
        historyRepository: context.read<HistoryRepository>(),
        initialState: MatrixState.tryFromParameters(parameters),
      ),
      child: const MatrixViewWidget(),
    );
  }
}

/// {@template matrix_view_widget}
/// The content of [MatrixView], which needs a [MatrixBloc] above it.
/// {@endtemplate}
@visibleForTesting
class MatrixViewWidget extends StatelessWidget {
  /// {@macro matrix_view_widget}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MatrixBloc>();
    final isCompact = WindowSize.of(context) == WindowSize.compact;

    void editCell(MatrixPosition position, String text) {
      bloc.add(MatrixCellEdited(position: position, text: text));
    }

    void selectCell(MatrixPosition? position) {
      bloc.add(MatrixCellSelected(position: position));
    }

    return BlocBuilder<MatrixBloc, MatrixState>(
      builder: (context, state) {
        final MatrixState(:analysis, :selectedCell) = state;

        return Column(
          children: [
            Expanded(
              child: ToolPage(
                destination: AppDestination.matrix,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: SolvoSpacing.s16,
                  children: [
                    SectionPair(
                      first: MatrixForm(
                        size: state.size,
                        cells: state.cells,
                        invalidCells: state.invalidCells,
                        selectedCell: selectedCell,
                        onSizeChanged: (size) => bloc.add(
                          MatrixSizeChanged(size: size),
                        ),
                        onCellEdited: editCell,
                        onCellSelected: isCompact ? selectCell : null,
                        onSubmitted: () => bloc.add(const MatrixSubmitted()),
                      ),
                      second: MatrixProperties(analysis: analysis),
                    ),
                    if (analysis != null) ...[
                      MatrixDecompositions(
                        analysis: analysis,
                        selected: state.decomposition,
                        onSelected: (decomposition) {
                          bloc.add(
                            MatrixDecompositionSelected(
                              decomposition: decomposition,
                            ),
                          );
                        },
                      ),
                      MatrixRelated(
                        analysis: analysis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (isCompact && selectedCell != null)
              MatrixEntryBar(
                cells: state.positions,
                position: selectedCell,
                label: context.l10n.matrixCellLabel(
                  selectedCell.row + 1,
                  selectedCell.column + 1,
                ),
                text: state.cells[selectedCell] ?? '',
                onEdited: (text) => editCell(selectedCell, text),
                onSelected: selectCell,
                onDone: () => selectCell(null),
              ),
          ],
        );
      },
    );
  }
}
