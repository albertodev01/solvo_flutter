import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/graph.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template system_view}
/// The page of the tool that solves systems of linear equations.
/// {@endtemplate}
class SystemView extends StatelessWidget {
  /// {@macro system_view}
  const new({
    this.parameters = const {},
    super.key,
  });

  /// The system to start from, as written by [SystemState.toParameters].
  ///
  /// They are only read when the page is created: to open another system, the
  /// page needs another key.
  final Map<String, String> parameters;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SystemBloc>(
      create: (context) => SystemBloc(
        historyRepository: context.read<HistoryRepository>(),
        initialState: SystemState.tryFromParameters(parameters),
      ),
      child: const SystemViewWidget(),
    );
  }
}

/// {@template system_view_widget}
/// The content of [SystemView], which needs a [SystemBloc] above it.
/// {@endtemplate}
@visibleForTesting
class SystemViewWidget extends StatelessWidget {
  /// {@macro system_view_widget}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SystemBloc>();
    final isCompact = WindowSize.of(context) == WindowSize.compact;

    void editCell(MatrixPosition position, String text) {
      bloc.add(SystemCellEdited(position: position, text: text));
    }

    void selectCell(MatrixPosition? position) {
      bloc.add(SystemCellSelected(position: position));
    }

    void submit() => bloc.add(const SystemSubmitted());

    return BlocBuilder<SystemBloc, SystemState>(
      builder: (context, state) {
        final SystemState(:result, :selectedCell) = state;
        final solution = result is SystemSolution ? result : null;
        final plot = solution?.plot;

        return Column(
          children: [
            Expanded(
              child: ToolPage(
                destination: AppDestination.system,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final hasRows =
                        constraints.maxWidth >= SectionPair.minWidth;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: SolvoSpacing.s16,
                      children: [
                        _Pair(
                          first: SystemForm(
                            size: state.size,
                            positions: state.positions,
                            cells: state.cells,
                            invalidCells: state.invalidCells,
                            selectedCell: selectedCell,
                            onSizeChanged: (size) => bloc.add(
                              SystemSizeChanged(size: size),
                            ),
                            onCellEdited: editCell,
                            onCellSelected: isCompact ? selectCell : null,
                            onSubmitted: submit,
                          ),
                          second: SystemMethodForm(
                            size: state.size,
                            method: state.method,
                            texts: state.texts,
                            starts: state.starts,
                            invalidFields: state.invalidFields,
                            invalidStarts: state.invalidStarts,
                            failure: result is SystemFailure ? result : null,
                            fillsHeight: hasRows,
                            onMethodSelected: (method) => bloc.add(
                              SystemMethodSelected(method: method),
                            ),
                            onFieldEdited: (field, text) => bloc.add(
                              SystemFieldEdited(field: field, text: text),
                            ),
                            onStartEdited: (index, text) => bloc.add(
                              SystemStartEdited(index: index, text: text),
                            ),
                            onSubmitted: submit,
                          ),
                        ),
                        _Pair(
                          first: SystemSolutionCard(solution: solution),
                          second: SystemWorkCard(
                            solution: solution,
                            layout: switch ((hasRows, isCompact)) {
                              (true, _) => SystemWorkLayout.besideSolution,
                              (_, true) => SystemWorkLayout.phone,
                              _ => SystemWorkLayout.belowSolution,
                            },
                          ),
                        ),
                        if (plot != null)
                          WideGraphBox(child: SystemGraph(plot: plot)),
                      ],
                    );
                  },
                ),
              ),
            ),
            if (isCompact && selectedCell != null)
              MatrixEntryBar(
                cells: state.positions,
                position: selectedCell,
                label: SystemForm.labelOf(context.l10n, selectedCell),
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

/// Two cards of the page. The first one is wider, because the augmented matrix
/// has one more column than the other matrices.
class _Pair extends StatelessWidget {
  const new({
    required this.first,
    required this.second,
  });

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return SectionPair(
      first: first,
      second: second,
      firstFlex: 5,
      secondFlex: 4,
    );
  }
}
