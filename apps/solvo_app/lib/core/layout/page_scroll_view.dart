import 'package:flutter/widgets.dart';
import 'package:solvo_app/core/layout/limited_width.dart';

/// {@template page_scroll_view}
/// Centers the content of a page, with a [LimitedWidth], and scrolls only when
/// the window is too short for it.
/// {@endtemplate}
class PageScrollView extends StatelessWidget {
  /// {@macro page_scroll_view}
  const new({
    required this.padding,
    required this.child,
    this.centersVertically = true,
    super.key,
  });

  /// The space around [child], which scrolls with it.
  final EdgeInsets padding;

  /// The content of the page.
  final Widget child;

  /// Whether [child] is in the middle of windows taller than it, instead of at
  /// the top.
  final bool centersVertically;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: centersVertically ? constraints.maxHeight : 0,
          ),
          child: Padding(
            padding: padding,
            child: Center(child: LimitedWidth(child: child)),
          ),
        ),
      ),
    );
  }
}
