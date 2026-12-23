import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/l10n/l10n.dart';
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
    required this.history,
    required this.onToolSelected,
    super.key,
  });

  /// The past calculations, from the newest to the oldest.
  final List<HistoryEntry> history;

  /// Called with the tool of the tapped card.
  final ValueChanged<AppDestination> onToolSelected;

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
          _HomeSection(
            title: l10n.homeHistoryTitle,
            child: HistoryList(entries: history),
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
        Row(
          spacing: SolvoSpacing.s12,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: context.textTheme.titleLarge),
              ),
            ),
            ?trailing,
          ],
        ),
        child,
      ],
    );
  }
}
