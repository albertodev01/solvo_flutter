import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template home_view}
/// The page the user lands on at startup, which introduces every tool.
///
/// The layout adapts to the [WindowSize]. The navigation around the page comes
/// from [AppShell].
/// {@endtemplate}
class HomeView extends StatelessWidget {
  /// {@macro home_view}
  const new({
    required this.onToolSelected,
    super.key,
  });

  /// Called with the tool of the tapped card.
  final ValueChanged<AppDestination> onToolSelected;

  @override
  Widget build(BuildContext context) {
    final compact = WindowSize.of(context) == WindowSize.compact;

    return SingleChildScrollView(
      padding: EdgeInsets.all(compact ? SolvoSpacing.s20 : SolvoSpacing.s32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: compact ? SolvoSpacing.s20 : SolvoSpacing.s32,
        children: [
          HomeHeader(compact: compact),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SolvoSpacing.s16,
            children: [
              if (!compact)
                Semantics(
                  header: true,
                  child: Text(
                    context.l10n.homeToolsTitle,
                    style: context.textTheme.titleLarge,
                  ),
                ),
              ToolGrid(
                compact: compact,
                onToolSelected: onToolSelected,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
