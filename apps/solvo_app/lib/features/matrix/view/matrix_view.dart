import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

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
    final isCompact = WindowSize.of(context) == WindowSize.compact;

    return Column(
      children: [
        const Expanded(child: _Page()),
        if (isCompact) const _EntryBar(),
      ],
    );
  }
}

/// The form with the results, once there are some.
///
/// The form is constant, so new results don't build it again. The selector is
/// above the whole page because the results change how many sections it has.
class _Page extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final isCompact = WindowSize.of(context) == WindowSize.compact;
    const form = _FormSection();

    return BlocSelector<MatrixBloc, MatrixState, MatrixAnalysis?>(
      selector: (state) => state.analysis,
      builder: (context, analysis) {
        final properties = MatrixProperties(analysis: analysis);

        return ToolPage.sections(
          destination: AppDestination.matrix,
          sections: [
            // Separate on phones, to only build the ones near the screen.
            if (isCompact) ...[
              form,
              properties,
            ] else
              SectionPair(first: form, second: properties),
            if (analysis != null) ...[
              _DecompositionsSection(analysis: analysis),
              MatrixRelated(analysis: analysis),
            ],
          ],
        );
      },
    );
  }
}

class _FormSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MatrixBloc>();
    final isCompact = WindowSize.of(context) == WindowSize.compact;

    return BlocSelector<MatrixBloc, MatrixState, MatrixState>(
      selector: (state) => state.input,
      builder: (context, input) => MatrixForm(
        size: input.size,
        cells: input.cells,
        invalidCells: input.invalidCells,
        selectedCell: input.selectedCell,
        onSizeChanged: (size) => bloc.add(MatrixSizeChanged(size: size)),
        onCellEdited: (position, text) => bloc.add(
          MatrixCellEdited(position: position, text: text),
        ),
        onCellSelected: isCompact
            ? (position) => bloc.add(MatrixCellSelected(position: position))
            : null,
        onSubmitted: () => bloc.add(const MatrixSubmitted()),
      ),
    );
  }
}

class _DecompositionsSection extends StatelessWidget {
  const new({required this.analysis});

  final MatrixAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MatrixBloc, MatrixState, Decomposition>(
      selector: (state) => state.decomposition,
      builder: (context, selected) => MatrixDecompositions(
        analysis: analysis,
        selected: selected,
        onSelected: (decomposition) => context.read<MatrixBloc>().add(
          MatrixDecompositionSelected(decomposition: decomposition),
        ),
      ),
    );
  }
}

/// The [MatrixEntryBar] of the selected cell, on phones.
class _EntryBar extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MatrixBloc>();

    void selectCell(MatrixPosition? position) {
      bloc.add(MatrixCellSelected(position: position));
    }

    return BlocSelector<MatrixBloc, MatrixState, MatrixState>(
      selector: (state) => state.input,
      builder: (context, input) {
        final selectedCell = input.selectedCell;
        if (selectedCell == null) {
          return const SizedBox.shrink();
        }

        return MatrixEntryBar(
          cells: input.positions,
          position: selectedCell,
          label: context.l10n.matrixCellLabel(
            selectedCell.row + 1,
            selectedCell.column + 1,
          ),
          text: input.cells[selectedCell] ?? '',
          onEdited: (text) => bloc.add(
            MatrixCellEdited(position: selectedCell, text: text),
          ),
          onSelected: selectCell,
          onDone: () => selectCell(null),
        );
      },
    );
  }
}
