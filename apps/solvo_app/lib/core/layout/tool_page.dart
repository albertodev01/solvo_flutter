import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/eyebrow.dart';
import 'package:solvo_app/core/layout/limited_width.dart';
import 'package:solvo_app/core/layout/page_scroll_view.dart';
import 'package:solvo_app/core/layout/window_size.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template tool_page}
/// The scrollable layout shared by the pages of every tool: a title with
/// [child] below.
///
/// The page is in the middle of windows larger than it. On phones it starts
/// from the top, because it would move each time the keyboard opens.
///
/// On phones, the solvers have no title of their own because the shell
/// already shows one above them.
/// {@endtemplate}
class ToolPage extends StatelessWidget {
  /// {@macro tool_page}
  const new({
    required this.destination,
    required this.child,
    this.minFillHeight,
    super.key,
  });

  /// The tool the page belongs to.
  final AppDestination destination;

  /// The content of the page.
  final Widget child;

  /// When set, the page is as tall as the window and [child] gets the height
  /// left below the title. The page only scrolls in windows shorter than this.
  ///
  /// When null, the page is as tall as its content.
  final double? minFillHeight;

  @override
  Widget build(BuildContext context) {
    final compact = WindowSize.of(context) == WindowSize.compact;
    final hasTitle = !compact || destination.group != DestinationGroup.solve;

    final minFillHeight = this.minFillHeight;
    final padding = EdgeInsets.all(
      compact ? SolvoSpacing.s16 : SolvoSpacing.s24,
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: compact ? SolvoSpacing.s16 : SolvoSpacing.s24,
      children: [
        if (hasTitle) _PageTitle(destination: destination, compact: compact),
        if (minFillHeight == null) child else Expanded(child: child),
      ],
    );

    if (minFillHeight == null) {
      return PageScrollView(
        padding: padding,
        centersVertically: !compact,
        child: content,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: SizedBox(
          height: math.max(constraints.maxHeight, minFillHeight),
          child: Padding(
            padding: padding,
            child: LimitedWidth(child: content),
          ),
        ),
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
