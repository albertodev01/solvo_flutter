import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/graph.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template polynomial_view}
/// The page of the polynomial equations tool.
/// {@endtemplate}
class PolynomialView extends StatelessWidget {
  /// {@macro polynomial_view}
  const new({
    this.parameters = const {},
    super.key,
  });

  /// The equation to start from, as written by [PolynomialState.toParameters].
  ///
  /// They are only read when the page is created: to open another equation,
  /// the page needs another key.
  final Map<String, String> parameters;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PolynomialBloc>(
      create: (context) => PolynomialBloc(
        historyRepository: context.read<HistoryRepository>(),
        initialState: PolynomialState.tryFromParameters(parameters),
      ),
      child: const PolynomialViewWidget(),
    );
  }
}

/// {@template polynomial_view_widget}
/// The content of [PolynomialView], which needs a [PolynomialBloc] above it.
/// {@endtemplate}
@visibleForTesting
class PolynomialViewWidget extends StatelessWidget {
  /// {@macro polynomial_view_widget}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PolynomialBloc>();

    return BlocBuilder<PolynomialBloc, PolynomialState>(
      builder: (context, state) {
        return ToolPage(
          destination: AppDestination.polynomial,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final hasRow = width >= SectionPair.minWidth;
              final formWidth = hasRow ? (width - SolvoSpacing.s16) / 2 : width;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SolvoSpacing.s16,
                children: [
                  SectionPair(
                    first: PolynomialForm(
                      degree: state.degree,
                      isAnyDegree: state.isAnyDegree,
                      equation: state.equation,
                      texts: state.texts,
                      invalidPowers: state.invalidPowers,
                      isWide: formWidth >= PolynomialForm.wideWidth,
                      onDegreeChanged: (degree, {required isAnyDegree}) {
                        bloc.add(
                          PolynomialDegreeChanged(
                            degree: degree,
                            isAnyDegree: isAnyDegree,
                          ),
                        );
                      },
                      onCoefficientEdited: (power, text) {
                        bloc.add(
                          PolynomialCoefficientEdited(power: power, text: text),
                        );
                      },
                      onCleared: () => bloc.add(const PolynomialCleared()),
                      onSubmitted: () => bloc.add(const PolynomialSubmitted()),
                    ),
                    second: PolynomialResult(
                      solution: state.solution,
                      hasFailed: state.hasFailed,
                      fillsHeight: hasRow,
                    ),
                  ),
                  _GraphSection(solution: state.solution),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// The graph, or why there isn't one.
class _GraphSection extends StatelessWidget {
  const new({required this.solution});

  static const _compactHeight = 300.0;

  final PolynomialSolution? solution;

  @override
  Widget build(BuildContext context) {
    final solution = this.solution;

    if (solution != null && solution.plot == null) {
      return SolvoSectionCard(
        child: SolvoNote(
          context.l10n.polynomialGraphMissing,
          textAlign: TextAlign.center,
        ),
      );
    }

    final graph = PolynomialGraph(
      equation: solution?.equationText ?? '',
      plot: solution?.plot,
    );
    return WindowSize.of(context) == WindowSize.compact
        ? SizedBox(height: _compactHeight, child: graph)
        : WideGraphBox(child: graph);
  }
}
