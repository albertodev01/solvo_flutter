import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/graph.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template integral_view}
/// The page of the definite integrals tool.
/// {@endtemplate}
class IntegralView extends StatelessWidget {
  /// {@macro integral_view}
  const new({
    this.parameters = const {},
    super.key,
  });

  /// The integral to start from, as written by [IntegralState.toParameters].
  ///
  /// They are only read when the page is created: to open another integral, the
  /// page needs another key.
  final Map<String, String> parameters;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<IntegralBloc>(
      create: (context) => IntegralBloc(
        historyRepository: context.read<HistoryRepository>(),
        initialState: IntegralState.tryFromParameters(parameters),
      ),
      child: const IntegralViewWidget(),
    );
  }
}

/// {@template integral_view_widget}
/// The content of [IntegralView], which needs an [IntegralBloc] above it.
/// {@endtemplate}
@visibleForTesting
class IntegralViewWidget extends StatelessWidget {
  /// {@macro integral_view_widget}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<IntegralBloc>();
    final windowSize = WindowSize.of(context);

    void selectRule(IntegrationRule rule) {
      bloc.add(IntegralRuleSelected(rule: rule));
    }

    return BlocBuilder<IntegralBloc, IntegralState>(
      builder: (context, state) {
        final IntegralState(:solution, :rule) = state;
        final form = IntegralForm(
          functionText: state.functionText,
          lowerText: state.lowerText,
          upperText: state.upperText,
          invalidFields: state.invalidFields,
          intervals: state.intervals,
          onEdited: (field, text) {
            bloc.add(IntegralFieldEdited(field: field, text: text));
          },
          onIntervalsChanged: (intervals) {
            bloc.add(IntegralIntervalsChanged(intervals: intervals));
          },
          onSubmitted: () => bloc.add(const IntegralSubmitted()),
          ruleSelector: windowSize == WindowSize.expanded
              ? RuleSelector(selected: rule, onSelected: selectRule)
              : null,
        );
        final graph = IntegralGraph(solution: solution);
        final ruleList = RuleList(
          solution: solution,
          selected: rule,
          onSelected: selectRule,
        );

        return ToolPage(
          destination: AppDestination.integral,
          child: switch (windowSize) {
            WindowSize.compact => _CompactLayout(
              form: form,
              result: IntegralResult(solution: solution, rule: rule),
              graph: graph,
              ruleList: ruleList,
            ),
            WindowSize.medium => _MediumLayout(
              form: form,
              result: IntegralResult(solution: solution, rule: rule),
              graph: graph,
              ruleList: ruleList,
            ),
            WindowSize.expanded => _ExpandedLayout(
              form: form,
              results: _ResultsCard(solution: solution, rule: rule),
              graph: graph,
            ),
          },
        );
      },
    );
  }
}

/// Everything in one column, on phones.
class _CompactLayout extends StatelessWidget {
  const new({
    required this.form,
    required this.result,
    required this.graph,
    required this.ruleList,
  });

  static const _graphHeight = 300.0;

  final IntegralForm form;
  final IntegralResult result;
  final IntegralGraph graph;
  final RuleList ruleList;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s16,
      children: [
        form,
        result,
        SizedBox(height: _graphHeight, child: graph),
        ruleList,
      ],
    );
  }
}

/// The result and the graph above the input and the rules, on tablets.
class _MediumLayout extends StatelessWidget {
  const new({
    required this.form,
    required this.result,
    required this.graph,
    required this.ruleList,
  });

  static const _graphHeight = 460.0;

  /// The smallest width with the input and the rules side by side.
  static const _rowMinWidth = 600.0;

  final IntegralForm form;
  final IntegralResult result;
  final IntegralGraph graph;
  final RuleList ruleList;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s16,
      children: [
        result,
        SizedBox(height: _graphHeight, child: graph),
        LayoutBuilder(
          builder: (context, constraints) {
            final hasRow = constraints.maxWidth >= _rowMinWidth;

            // A Flex keeps the text of the form when the direction changes.
            return Flex(
              direction: hasRow ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: hasRow
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.stretch,
              spacing: SolvoSpacing.s16,
              children: [
                Flexible(flex: hasRow ? 1 : 0, child: form),
                Flexible(flex: hasRow ? 1 : 0, child: ruleList),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The input and the results side by side above the graph, on desktops.
class _ExpandedLayout extends StatelessWidget {
  const new({
    required this.form,
    required this.results,
    required this.graph,
  });

  final IntegralForm form;
  final _ResultsCard results;
  final IntegralGraph graph;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s16,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SolvoSpacing.s16,
            children: [
              Expanded(child: form),
              Expanded(child: results),
            ],
          ),
        ),
        WideGraphBox(child: graph),
      ],
    );
  }
}

/// The main result with the table that compares the rules.
class _ResultsCard extends StatelessWidget {
  const new({
    required this.solution,
    required this.rule,
  });

  final IntegralSolution? solution;
  final IntegrationRule rule;

  @override
  Widget build(BuildContext context) {
    final solution = this.solution;

    return SolvoSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SolvoSpacing.s12,
        children: [
          IntegralResult(
            solution: solution,
            rule: rule,
            size: SolvoValueTileSize.large,
          ),
          if (solution != null) RuleTable(solution: solution, selected: rule),
        ],
      ),
    );
  }
}
