import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/graph.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template nonlinear_view}
/// The page of the nonlinear equations tool.
/// {@endtemplate}
class NonlinearView extends StatelessWidget {
  /// {@macro nonlinear_view}
  const new({
    this.parameters = const {},
    super.key,
  });

  /// The equation to start from, as written by [NonlinearState.toParameters].
  ///
  /// They are only read when the page is created: to open another equation,
  /// the page needs another key.
  final Map<String, String> parameters;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NonlinearBloc>(
      create: (context) => NonlinearBloc(
        historyRepository: context.read<HistoryRepository>(),
        initialState: NonlinearState.tryFromParameters(parameters),
      ),
      child: const NonlinearViewWidget(),
    );
  }
}

/// {@template nonlinear_view_widget}
/// The content of [NonlinearView], which needs a [NonlinearBloc] above it.
/// {@endtemplate}
@visibleForTesting
class NonlinearViewWidget extends StatelessWidget {
  /// {@macro nonlinear_view_widget}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final isCompact = WindowSize.of(context) == WindowSize.compact;

    return ToolPage(
      destination: AppDestination.nonlinear,
      child: BlocSelector<NonlinearBloc, NonlinearState, NonlinearSolution?>(
        selector: (state) => state.solution,
        builder: (_, solution) {
          if (isCompact) {
            return _CompactLayout(solution: solution);
          }
          return _WideLayout(solution: solution);
        },
      ),
    );
  }
}

/// The input. It is constant in every layout, so a new solution doesn't build
/// it again.
class _FormSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<NonlinearBloc>();

    return BlocSelector<NonlinearBloc, NonlinearState, NonlinearState>(
      selector: (state) => state.input,
      builder: (context, input) => NonlinearForm(
        texts: input.texts,
        method: input.method,
        invalidFields: input.invalidFields,
        onEdited: (field, text) => bloc.add(
          NonlinearFieldEdited(
            field: field,
            text: text,
          ),
        ),
        onMethodSelected: (method) => bloc.add(
          NonlinearMethodSelected(
            method: method,
          ),
        ),
        onSubmitted: () => bloc.add(
          const NonlinearSubmitted(),
        ),
      ),
    );
  }
}

/// Everything in one column, on phones.
///
/// The guesses are at the end and don't scroll on their own: a list that
/// scrolls inside a page that scrolls is hard to use with a finger.
class _CompactLayout extends StatelessWidget {
  const new({required this.solution});

  static const _graphHeight = 300.0;

  final NonlinearSolution? solution;

  @override
  Widget build(BuildContext context) {
    final guesses = solution?.guesses ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s16,
      children: [
        const _FormSection(),
        SolvoSectionCard(
          child: NonlinearResult(solution: solution),
        ),
        SizedBox(
          height: _graphHeight,
          child: NonlinearGraph(solution: solution),
        ),
        if (guesses.isNotEmpty)
          SolvoSectionCard(
            title: context.l10n.nonlinearGuessesTitle,
            child: GuessTable(guesses: guesses),
          ),
      ],
    );
  }
}

/// The input and the results above the graph, side by side where there is
/// room. The guesses scroll inside the card with the results.
class _WideLayout extends StatelessWidget {
  const new({required this.solution});

  final NonlinearSolution? solution;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hasRow = constraints.maxWidth >= SectionPair.minWidth;
        final results = _ResultsCard(solution: solution, fillsHeight: hasRow);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SolvoSpacing.s16,
          children: [
            if (hasRow)
              EqualHeightGrid(
                columns: 2,
                gap: SolvoSpacing.s16,
                children: [
                  const _FormSection(),
                  results,
                ],
              )
            else ...[
              const _FormSection(),
              results,
            ],
            WideGraphBox(
              child: NonlinearGraph(
                solution: solution,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The result above the table with the guesses.
class _ResultsCard extends StatelessWidget {
  const new({
    required this.solution,
    required this.fillsHeight,
  });

  /// The smallest height of the table: the header and about three guesses.
  static const _minTableHeight = 140.0;

  /// The largest height of the table when nothing else limits it.
  static const _maxTableHeight = 280.0;

  final NonlinearSolution? solution;

  /// Whether the card is as tall as the one beside it, instead of depending on
  /// the number of guesses.
  final bool fillsHeight;

  @override
  Widget build(BuildContext context) {
    final guesses = solution?.guesses ?? const [];
    final table = GuessTable(guesses: guesses, scrollable: true);

    return SolvoSectionCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SolvoSpacing.s12,
        children: [
          NonlinearResult(solution: solution),
          if (guesses.isNotEmpty && fillsHeight)
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: _minTableHeight,
                ),
                child: Stack(
                  children: [
                    Positioned.fill(child: table),
                  ],
                ),
              ),
            ),
          if (guesses.isNotEmpty && !fillsHeight)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: _maxTableHeight),
              child: table,
            ),
        ],
      ),
    );
  }
}
