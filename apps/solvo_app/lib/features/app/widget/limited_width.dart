import 'package:flutter/widgets.dart';

/// {@template limited_width}
/// Centers the content of a page in windows wider than [maxWidth], because
/// very long lines and distant sections are hard to follow.
///
/// In a page that scrolls it has to be inside the scroll view, so that the
/// page also scrolls with the mouse on the empty sides.
/// {@endtemplate}
class LimitedWidth extends StatelessWidget {
  /// {@macro limited_width}
  const new({
    required this.child,
    super.key,
  });

  /// The content of the page.
  final Widget child;

  /// The largest width of the content of every page, without the padding.
  static const maxWidth = 1120.0;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
