import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template home_view}
/// The page the user lands on at startup, with every tool and the most recent
/// calculations.
///
/// The content is centered when the window is taller than it, and scrolls
/// otherwise. The navigation around the page comes from [AppShell], except for
/// the [ThemeModeToggle] on phones, because [AppBottomBar] has no room for it.
/// {@endtemplate}
class HomeView extends StatelessWidget {
  /// {@macro home_view}
  const new({
    required this.onToolSelected,
    required this.onHistoryItemOpened,
    super.key,
  });

  /// Called with the tool of the tapped card.
  final ValueChanged<AppDestination> onToolSelected;

  /// Called with the past calculation to open in its tool.
  final ValueChanged<HistoryItem> onHistoryItemOpened;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HistoryBloc>(
      create: (context) => HistoryBloc(
        historyRepository: context.read<HistoryRepository>(),
      )..add(const HistoryStarted()),
      child: HomeViewWidget(
        onToolSelected: onToolSelected,
        onHistoryItemOpened: onHistoryItemOpened,
      ),
    );
  }
}

/// {@template home_view_widget}
/// The content of [HomeView], which needs a [HistoryBloc] above it.
/// {@endtemplate}
@visibleForTesting
class HomeViewWidget extends StatelessWidget {
  /// {@macro home_view_widget}
  const new({
    required this.onToolSelected,
    required this.onHistoryItemOpened,
    super.key,
  });

  /// Called with the tool of the tapped card.
  final ValueChanged<AppDestination> onToolSelected;

  /// Called with the past calculation to open in its tool.
  final ValueChanged<HistoryItem> onHistoryItemOpened;

  static const _maxWidth = 1024.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final compact = WindowSize.of(context) == WindowSize.compact;
    final padding = compact ? SolvoSpacing.s20 : SolvoSpacing.s32;

    return _CenteredScrollView(
      padding: padding,
      maxWidth: _maxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SolvoSpacing.s32,
        children: [
          _HomeSection(
            title: l10n.homeToolsTitle,
            trailing: compact ? const ThemeModeToggle() : null,
            child: ToolGrid(
              compact: compact,
              onToolSelected: onToolSelected,
            ),
          ),
          BlocBuilder<HistoryBloc, HistoryState>(
            builder: (context, state) {
              final trailing = state.items.isEmpty
                  ? null
                  : ClearHistoryButton(
                      onCleared: () => context.read<HistoryBloc>().add(
                        const HistoryCleared(),
                      ),
                    );

              return _HomeSection(
                title: l10n.homeHistoryTitle,
                trailing: trailing,
                child: HistoryList(
                  items: state.items,
                  onOpened: onHistoryItemOpened,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Centers [child] in the space available, and scrolls when it doesn't fit.
class _CenteredScrollView extends StatelessWidget {
  const new({
    required this.padding,
    required this.maxWidth,
    required this.child,
  });

  final double padding;
  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeSection extends StatelessWidget {
  const new({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s16,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: SolvoSpacing.s12,
          runSpacing: SolvoSpacing.s8,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: context.textTheme.titleLarge),
            ),
            ?trailing,
          ],
        ),
        child,
      ],
    );
  }
}
