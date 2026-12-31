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
    return ToolPage(
      destination: AppDestination.integral,
      child: switch (WindowSize.of(context)) {
        WindowSize.compact => const _CompactLayout(),
        WindowSize.medium => const _MediumLayout(),
        WindowSize.expanded => const _ExpandedLayout(),
      },
    );
  }
}

/// Everything in one column, on phones.
class _CompactLayout extends StatelessWidget {
  const new();

  static const _graphHeight = 300.0;

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s16,
      children: [
        _FormSection(),
        _ResultSection(),
        SizedBox(height: _graphHeight, child: _GraphSection()),
        _RulesSection(),
      ],
    );
  }
}

/// The result and the graph above the input and the rules, on tablets.
class _MediumLayout extends StatelessWidget {
  const new();

  static const _graphHeight = 460.0;

  /// The smallest width with the input and the rules side by side.
  static const _rowMinWidth = 600.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s16,
      children: [
        const _ResultSection(),
        const SizedBox(height: _graphHeight, child: _GraphSection()),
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
                Flexible(flex: hasRow ? 1 : 0, child: const _FormSection()),
                Flexible(flex: hasRow ? 1 : 0, child: const _RulesSection()),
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
  const new();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s16,
      children: [
        EqualHeightGrid(
          columns: 2,
          gap: SolvoSpacing.s16,
          children: [
            _FormSection(ruleSelector: _RuleSelectorSection()),
            _ResultsCard(),
          ],
        ),
        WideGraphBox(child: _GraphSection()),
      ],
    );
  }
}

class _FormSection extends StatelessWidget {
  const new({this.ruleSelector});

  final Widget? ruleSelector;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<IntegralBloc>();

    return BlocSelector<IntegralBloc, IntegralState, IntegralState>(
      selector: (state) => state.input,
      builder: (context, input) => IntegralForm(
        functionText: input.functionText,
        lowerText: input.lowerText,
        upperText: input.upperText,
        invalidFields: input.invalidFields,
        intervals: input.intervals,
        onEdited: (field, text) => bloc.add(
          IntegralFieldEdited(field: field, text: text),
        ),
        onIntervalsChanged: (intervals) => bloc.add(
          IntegralIntervalsChanged(intervals: intervals),
        ),
        onSubmitted: () => bloc.add(const IntegralSubmitted()),
        ruleSelector: ruleSelector,
      ),
    );
  }
}

class _RuleSelectorSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<IntegralBloc, IntegralState, IntegrationRule>(
      selector: (state) => state.rule,
      builder: (context, rule) => RuleSelector(
        selected: rule,
        onSelected: (rule) => context.read<IntegralBloc>().add(
          IntegralRuleSelected(rule: rule),
        ),
      ),
    );
  }
}

class _GraphSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<IntegralBloc, IntegralState, IntegralSolution?>(
      selector: (state) => state.solution,
      builder: (context, solution) => IntegralGraph(solution: solution),
    );
  }
}

/// Builds what depends on the solution and on the selected rule.
class _SolutionSelector extends StatelessWidget {
  const new({required this.builder});

  final Widget Function(IntegralSolution? solution, IntegrationRule rule)
  builder;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      IntegralBloc,
      IntegralState,
      (IntegralSolution?, IntegrationRule)
    >(
      selector: (state) => (state.solution, state.rule),
      builder: (context, selected) => builder(selected.$1, selected.$2),
    );
  }
}

class _ResultSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return _SolutionSelector(
      builder: (solution, rule) => IntegralResult(
        solution: solution,
        rule: rule,
      ),
    );
  }
}

class _RulesSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return _SolutionSelector(
      builder: (solution, rule) => RuleList(
        solution: solution,
        selected: rule,
        onSelected: (rule) => context.read<IntegralBloc>().add(
          IntegralRuleSelected(rule: rule),
        ),
      ),
    );
  }
}

/// The main result with the table that compares the rules.
class _ResultsCard extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SolvoSectionCard(
      child: _SolutionSelector(
        builder: (solution, rule) => Column(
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
      ),
    );
  }
}
