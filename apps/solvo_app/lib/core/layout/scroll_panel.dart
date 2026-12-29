import 'package:material_ui/material_ui.dart';

/// {@template scroll_panel}
/// Content that scrolls inside a part of a page, with a scrollbar that is
/// always visible when it doesn't fit: without it, the last visible line could
/// look like the end.
///
/// It is as tall as [child], up to the available height.
/// {@endtemplate}
class ScrollPanel extends StatefulWidget {
  /// {@macro scroll_panel}
  const new({
    required this.child,
    super.key,
  });

  /// The content.
  final Widget child;

  @override
  State<ScrollPanel> createState() => _ScrollPanelState();
}

class _ScrollPanelState extends State<ScrollPanel> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _controller,
      thumbVisibility: true,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(
          controller: _controller,
          child: widget.child,
        ),
      ),
    );
  }
}
