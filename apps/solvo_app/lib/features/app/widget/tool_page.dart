import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template tool_page}
/// The scrollable layout shared by the pages of every tool: a title with
/// [child] below.
///
/// On phones, the solvers have no title of their own because the shell
/// already shows a [SolverHeader] above them.
/// {@endtemplate}
class ToolPage extends StatelessWidget {
  /// {@macro tool_page}
  const new({
    required this.destination,
    required this.child,
    super.key,
  });

  /// The tool the page belongs to.
  final AppDestination destination;

  /// The content of the page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final compact = WindowSize.of(context) == WindowSize.compact;
    final hasTitle = !compact || destination.group != DestinationGroup.solve;

    return SingleChildScrollView(
      padding: EdgeInsets.all(compact ? SolvoSpacing.s16 : SolvoSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: compact ? SolvoSpacing.s16 : SolvoSpacing.s24,
        children: [
          if (hasTitle) _PageTitle(destination: destination, compact: compact),
          child,
        ],
      ),
    );
  }
}

class _PageTitle extends StatelessWidget {
  const new({
    required this.destination,
    required this.compact,
  });

  final AppDestination destination;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SolvoSpacing.s4,
      children: [
        if (!compact) Eyebrow(destination.group.label(l10n)),
        Semantics(
          header: true,
          child: Text(
            destination.title(l10n),
            style: compact ? textTheme.headlineMedium : textTheme.displaySmall,
          ),
        ),
      ],
    );
  }
}
