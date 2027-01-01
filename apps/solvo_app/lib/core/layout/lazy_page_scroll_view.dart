import 'package:flutter/widgets.dart';

/// {@template lazy_page_scroll_view}
/// A column of sections that scrolls and only builds those near the screen.
///
/// It is for phones, where most of a long page is out of sight: building all
/// of it in the frame that shows new results would be too slow. The height of
/// the page is an estimate until the user reaches the end, so it can't be
/// centered vertically like in a `PageScrollView`.
///
/// Sections far from the screen lose their state.
/// {@endtemplate}
class LazyPageScrollView extends StatelessWidget {
  /// {@macro lazy_page_scroll_view}
  const new({
    required this.padding,
    required this.spacing,
    required this.header,
    required this.sections,
    super.key,
  });

  /// The space around the content, which scrolls with it.
  final EdgeInsets padding;

  /// The space above each one of the [sections].
  final double spacing;

  /// The top of the page, usually a form.
  ///
  /// It is always built, so that its fields can scroll themselves into view
  /// from any point of the page.
  final Widget header;

  /// What is below [header], from top to bottom.
  final List<Widget> sections;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: padding.copyWith(bottom: 0),
          sliver: SliverToBoxAdapter(child: header),
        ),
        SliverPadding(
          padding: padding.copyWith(top: 0),
          sliver: SliverList.builder(
            itemCount: sections.length,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(top: spacing),
              child: sections[index],
            ),
          ),
        ),
      ],
    );
  }
}
