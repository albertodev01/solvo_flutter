import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/core/theme/theme.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template home_view}
/// The page the user lands on at startup, with every tool and the most recent
/// calculations.
///
/// The content is centered when the window is taller than it, and scrolls
/// otherwise. The navigation around the page comes from the shell, except for
/// the [ThemeModeToggle] on phones, because the bottom bar has no room for it.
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final compact = WindowSize.of(context) == WindowSize.compact;
    final padding = compact ? SolvoSpacing.s20 : SolvoSpacing.s32;

    return PageScrollView(
      padding: EdgeInsets.all(padding),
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
          _HistorySection(
            onOpened: onHistoryItemOpened,
          ),
        ],
      ),
    );
  }
}

/// The most recent calculations, which only change while the page is visible.
class _HistorySection extends StatefulWidget {
  const new({required this.onOpened});

  final ValueChanged<HistoryItem> onOpened;

  @override
  State<_HistorySection> createState() => _HistorySectionState();
}

class _HistorySectionState extends State<_HistorySection> {
  /// What was built last. Flutter skips a widget when it gets the same instance
  /// again.
  Widget? _section;

  @override
  Widget build(BuildContext context) {
    // The router disables the tickers of the hidden pages. Reading them here
    // builds the section again when the page is back.
    final isVisible = TickerMode.valuesOf(context).enabled;

    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        final section = _section;
        if (section != null && !isVisible) {
          return section;
        }

        return _section = _HomeSection(
          title: context.l10n.homeHistoryTitle,
          trailing: state.items.isEmpty
              ? null
              : ClearHistoryButton(
                  onCleared: () => context.read<HistoryBloc>().add(
                    const HistoryCleared(),
                  ),
                ),
          child: HistoryList(
            items: state.items,
            onOpened: widget.onOpened,
          ),
        );
      },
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
