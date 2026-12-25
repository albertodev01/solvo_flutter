import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template plot_view}
/// The page of the function plot tool.
/// {@endtemplate}
class PlotView extends StatelessWidget {
  /// {@macro plot_view}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PlotBloc>(
      create: (_) => PlotBloc(),
      child: const PlotViewWidget(),
    );
  }
}

/// {@template plot_view_widget}
/// The content of [PlotView], which needs a [PlotBloc] above it.
/// {@endtemplate}
@visibleForTesting
class PlotViewWidget extends StatelessWidget {
  /// {@macro plot_view_widget}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = WindowSize.of(context) == WindowSize.compact;

    return BlocBuilder<PlotBloc, PlotState>(
      builder: (context, state) {
        final list = FunctionList(
          functions: state.functions,
          onChanged: (id, text) {
            context.read<PlotBloc>().add(
              PlotFunctionEdited(id: id, text: text),
            );
          },
          onVisibilityToggled: (id) {
            context.read<PlotBloc>().add(
              PlotFunctionVisibilityToggled(id: id),
            );
          },
          onRemoved: (id) => context.read<PlotBloc>().add(
            PlotFunctionRemoved(id: id),
          ),
        );

        final graph = PlotGraph(
          functions: state.functions,
          trace: state.trace,
          compact: compact,
          bottomInset: compact ? FunctionsSheet.cornerRadius : 0,
          onTap: (position, tolerance) {
            context.read<PlotBloc>().add(
              PlotTapped(position: position, tolerance: tolerance),
            );
          },
        );

        if (compact) {
          return _CompactLayout(
            graph: graph,
            sheet: FunctionsSheet(
              list: list,
              onAdd: () => context.read<PlotBloc>().add(
                const PlotFunctionAdded(),
              ),
            ),
          );
        }

        return ToolPage(
          destination: AppDestination.plot,
          minFillHeight: _WideLayout.minHeight,
          child: _WideLayout(
            graph: graph,
            card: FunctionsCard(
              list: list,
              onAdded: (text) => context.read<PlotBloc>().add(
                PlotFunctionAdded(text: text),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The graph with the functions in a sheet below, on phones.
class _CompactLayout extends StatelessWidget {
  const new({
    required this.graph,
    required this.sheet,
  });

  final PlotGraph graph;
  final FunctionsSheet sheet;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sheetHeight = constraints.maxHeight * FunctionsSheet.minSize;

        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              bottom: sheetHeight - FunctionsSheet.cornerRadius,
              child: graph,
            ),
            const Positioned(
              left: SolvoSpacing.s12,
              top: SolvoSpacing.s12,
              child: _CompactTitle(),
            ),
            sheet,
          ],
        );
      },
    );
  }
}

class _CompactTitle extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: SolvoBorderRadius.r12,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SolvoSpacing.s16,
            vertical: SolvoSpacing.s8,
          ),
          child: Semantics(
            header: true,
            child: Text(
              AppDestination.plot.shortLabel(context.l10n),
              style: context.textTheme.titleLarge,
            ),
          ),
        ),
      ),
    );
  }
}

/// The functions beside the graph or, when there isn't enough width, below it.
class _WideLayout extends StatelessWidget {
  const new({
    required this.graph,
    required this.card,
  });

  final PlotGraph graph;
  final FunctionsCard card;

  /// The smallest height at which both parts are still usable.
  static const minHeight = 640.0;
  static const _rowMinWidth = 840.0;
  static const _cardWidth = 340.0;

  @override
  Widget build(BuildContext context) {
    final framedGraph = Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(borderRadius: SolvoBorderRadius.r16),
      foregroundDecoration: BoxDecoration(
        borderRadius: SolvoBorderRadius.r16,
        border: Border.all(
          color: context.colors.border,
          width: SolvoSpacing.s2,
        ),
      ),
      child: graph,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _rowMinWidth) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SolvoSpacing.s16,
            children: [
              SizedBox(width: _cardWidth, child: card),
              Expanded(child: framedGraph),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SolvoSpacing.s16,
          children: [
            Expanded(flex: 3, child: framedGraph),
            Expanded(flex: 2, child: card),
          ],
        );
      },
    );
  }
}
