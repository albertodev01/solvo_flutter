import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/graph/graph.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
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
    if (WindowSize.of(context) == WindowSize.compact) {
      return const _CompactLayout();
    }

    return const ToolPage(
      destination: AppDestination.plot,
      minFillHeight: _WideLayout.minHeight,
      child: _WideLayout(),
    );
  }
}

/// The curves with the traced point: a tap on them only builds this section.
class _GraphSection extends StatelessWidget {
  const new({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    // It shows the whole state, except for the identifier of the next function.
    return BlocBuilder<PlotBloc, PlotState>(
      builder: (context, state) => PlotGraph(
        functions: state.functions,
        trace: state.trace,
        compact: compact,
        bottomInset: compact ? FunctionsSheet.cornerRadius : 0,
        onTap: (position, tolerance) => context.read<PlotBloc>().add(
          PlotTapped(position: position, tolerance: tolerance),
        ),
      ),
    );
  }
}

class _ListSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PlotBloc>();

    return BlocSelector<PlotBloc, PlotState, List<PlotFunction>>(
      selector: (state) => state.functions,
      builder: (context, functions) => FunctionList(
        functions: functions,
        onChanged: (id, text) => bloc.add(
          PlotFunctionEdited(id: id, text: text),
        ),
        onVisibilityToggled: (id) => bloc.add(
          PlotFunctionVisibilityToggled(id: id),
        ),
        onRemoved: (id) => bloc.add(PlotFunctionRemoved(id: id)),
      ),
    );
  }
}

/// The graph with the functions in a sheet below, on phones.
class _CompactLayout extends StatelessWidget {
  const new();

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
              child: const _GraphSection(compact: true),
            ),
            const Positioned(
              left: SolvoSpacing.s12,
              top: SolvoSpacing.s12,
              child: _CompactTitle(),
            ),
            FunctionsSheet(
              list: const _ListSection(),
              onAdd: () => context.read<PlotBloc>().add(
                const PlotFunctionAdded(),
              ),
            ),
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
  const new();

  /// The smallest height at which both parts are still usable.
  static const minHeight = 640.0;
  static const _rowMinWidth = 840.0;
  static const _cardWidth = 340.0;

  @override
  Widget build(BuildContext context) {
    const framedGraph = GraphFrame(child: _GraphSection(compact: false));
    final card = FunctionsCard(
      list: const _ListSection(),
      onAdded: (text) => context.read<PlotBloc>().add(
        PlotFunctionAdded(text: text),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _rowMinWidth) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SolvoSpacing.s16,
            children: [
              SizedBox(width: _cardWidth, child: card),
              const Expanded(child: framedGraph),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SolvoSpacing.s16,
          children: [
            const Expanded(flex: 3, child: framedGraph),
            Expanded(flex: 2, child: card),
          ],
        );
      },
    );
  }
}
