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
    if (WindowSize.of(context) != WindowSize.expanded) {
      return const _PanelLayout();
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

/// The graph with a button that opens the functions, on phones and tablets.
class _PanelLayout extends StatelessWidget {
  const new();

  /// The space on each side of the button for those of the graph.
  static const double _buttonMargin = SolvoSpacing.s64;

  /// Opens the functions over the graph, with an empty one to type in when
  /// there are none, and removes those left empty when the user has finished.
  Future<void> _openPanel(BuildContext context) async {
    final bloc = context.read<PlotBloc>();
    if (bloc.state.functions.isEmpty) {
      bloc.add(const PlotFunctionAdded());
    }

    // On phones, the closest navigator would leave the bottom bar below the
    // panel. On tablets, the other one would center the panel in the window
    // instead of the graph, over the navigation rail.
    final navigator = Navigator.of(
      context,
      rootNavigator: WindowSize.of(context) == WindowSize.compact,
    );
    final route = FunctionsPanel.createRoute(
      context,
      builder: (_) => BlocProvider<PlotBloc>.value(
        value: bloc,
        child: _PanelSection(onDone: navigator.pop),
      ),
    );
    navigator.push(route);

    // Without waiting for the animation, the panel would shrink as it closes.
    await route.completed;
    // The route also completes when the page is removed with the panel open.
    if (!bloc.isClosed) {
      bloc.add(const PlotEmptyFunctionsRemoved());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _GraphSection(compact: WindowSize.of(context) == WindowSize.compact),
        const Positioned(
          left: SolvoSpacing.s12,
          top: SolvoSpacing.s12,
          child: _FloatingTitle(),
        ),
        Positioned(
          left: _buttonMargin,
          right: _buttonMargin,
          bottom: SolvoSpacing.s12,
          child: _ButtonSection(onPressed: () => _openPanel(context)),
        ),
      ],
    );
  }
}

class _PanelSection extends StatelessWidget {
  const new({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PlotBloc, PlotState, bool>(
      selector: (state) => state.isFull,
      builder: (context, isFull) => FunctionsPanel(
        list: const _ListSection(),
        onAdd: isFull
            ? null
            : () => context.read<PlotBloc>().add(const PlotFunctionAdded()),
        onDone: onDone,
      ),
    );
  }
}

class _ButtonSection extends StatelessWidget {
  const new({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PlotBloc, PlotState, int>(
      selector: (state) => state.functions.length,
      // On small phones, or with a large text, it is wider than its space.
      builder: (context, count) => FittedBox(
        fit: BoxFit.scaleDown,
        child: FunctionsButton(count: count, onPressed: onPressed),
      ),
    );
  }
}

class _FloatingTitle extends StatelessWidget {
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

/// The functions beside the graph, on desktops.
class _WideLayout extends StatelessWidget {
  const new();

  /// The smallest height at which both parts are still usable.
  static const minHeight = 640.0;
  static const _cardWidth = 340.0;

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s16,
      children: [
        SizedBox(width: _cardWidth, child: _CardSection()),
        Expanded(
          child: GraphFrame(child: _GraphSection(compact: false)),
        ),
      ],
    );
  }
}

class _CardSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PlotBloc, PlotState, bool>(
      selector: (state) => state.isFull,
      builder: (context, isFull) => FunctionsCard(
        list: const _ListSection(),
        onAdded: isFull
            ? null
            : (text) => context.read<PlotBloc>().add(
                PlotFunctionAdded(text: text),
              ),
      ),
    );
  }
}
