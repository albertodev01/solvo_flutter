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
    return Column(
      children: [
        const Expanded(
          child: ToolPage(
            destination: AppDestination.system,
            child: _Sections(),
          ),
        ),
        if (WindowSize.of(context) == WindowSize.compact) const _EntryBar(),
      ],
    );
  }
}

/// The forms above the results.
class _Sections extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final isCompact = WindowSize.of(context) == WindowSize.compact;

    return LayoutBuilder(
      builder: (context, constraints) {
        final hasRows = constraints.maxWidth >= SectionPair.minWidth;
        // It is outside of the selector, so a new result doesn't build it
        // again.
        final forms = _Pair(
          first: const _FormSection(),
          second: _MethodSection(fillsHeight: hasRows),
        );

        return BlocSelector<SystemBloc, SystemState, SystemSolution?>(
          selector: (state) => switch (state.result) {
            final SystemSolution solution => solution,
            _ => null,
          },
          builder: (context, solution) {
            final plot = solution?.plot;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: SolvoSpacing.s16,
              children: [
                forms,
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
                if (plot != null) WideGraphBox(child: SystemGraph(plot: plot)),
              ],
            );
          },
        );
      },
    );
  }
}

class _FormSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SystemBloc>();
    final isCompact = WindowSize.of(context) == WindowSize.compact;

    return BlocSelector<SystemBloc, SystemState, SystemState>(
      selector: (state) => state.matrixInput,
      builder: (context, input) => SystemForm(
        size: input.size,
        positions: input.positions,
        cells: input.cells,
        invalidCells: input.invalidCells,
        selectedCell: input.selectedCell,
        onSizeChanged: (size) => bloc.add(SystemSizeChanged(size: size)),
        onCellEdited: (position, text) => bloc.add(
          SystemCellEdited(position: position, text: text),
        ),
        onCellSelected: isCompact
            ? (position) => bloc.add(SystemCellSelected(position: position))
            : null,
        onSubmitted: () => bloc.add(const SystemSubmitted()),
      ),
    );
  }
}

class _MethodSection extends StatelessWidget {
  const new({required this.fillsHeight});

  final bool fillsHeight;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SystemBloc>();

    return BlocSelector<
      SystemBloc,
      SystemState,
      ({SystemState input, SystemFailure? failure})
    >(
      selector: (state) => (
        input: state.methodInput,
        failure: switch (state.result) {
          final SystemFailure failure => failure,
          _ => null,
        },
      ),
      builder: (context, selected) {
        final (:input, :failure) = selected;

        return SystemMethodForm(
          size: input.size,
          method: input.method,
          texts: input.texts,
          starts: input.starts,
          invalidFields: input.invalidFields,
          invalidStarts: input.invalidStarts,
          failure: failure,
          fillsHeight: fillsHeight,
          onMethodSelected: (method) => bloc.add(
            SystemMethodSelected(method: method),
          ),
          onFieldEdited: (field, text) => bloc.add(
            SystemFieldEdited(field: field, text: text),
          ),
          onStartEdited: (index, text) => bloc.add(
            SystemStartEdited(index: index, text: text),
          ),
          onSubmitted: () => bloc.add(const SystemSubmitted()),
        );
      },
    );
  }
}

/// The [MatrixEntryBar] of the selected cell, on phones.
class _EntryBar extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SystemBloc>();

    void selectCell(MatrixPosition? position) {
      bloc.add(SystemCellSelected(position: position));
    }

    return BlocSelector<SystemBloc, SystemState, SystemState>(
      selector: (state) => state.matrixInput,
      builder: (context, input) {
        final selectedCell = input.selectedCell;
        if (selectedCell == null) {
          return const SizedBox.shrink();
        }

        return MatrixEntryBar(
          cells: input.positions,
          position: selectedCell,
          label: SystemForm.labelOf(context.l10n, selectedCell),
          text: input.cells[selectedCell] ?? '',
          onEdited: (text) => bloc.add(
            SystemCellEdited(position: selectedCell, text: text),
          ),
          onSelected: selectCell,
          onDone: () => selectCell(null),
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
