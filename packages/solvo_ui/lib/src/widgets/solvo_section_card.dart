import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/extensions/build_context_theme.dart';
import 'package:solvo_ui/src/tokens/solvo_radius.dart';
import 'package:solvo_ui/src/tokens/solvo_spacing.dart';

/// {@template solvo_section_card}
/// A panel that groups one part of a page, such as the input or the results.
///
/// The [title] and the [trailing] widget share the first line, and [trailing]
/// moves below when there isn't enough room for both.
///
/// ```dart
/// SolvoSectionCard(
///   title: 'Solutions',
///   trailing: const Text('Three real roots'),
///   child: RootsGrid(roots: state.roots),
/// )
/// ```
/// {@endtemplate}
class SolvoSectionCard extends StatelessWidget {
  /// {@macro solvo_section_card}
  const new({
    required this.child,
    this.title,
    this.trailing,
    super.key,
  });

  /// The content of the section.
  ///
  /// In a card with a fixed height, it can use all the space left below the
  /// title.
  final Widget child;

  /// The heading of the section.
  final String? title;

  /// A widget at the end of the title line, such as a control or a status.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final title = this.title;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: SolvoBorderRadius.r16,
      ),
      child: Padding(
        padding: const EdgeInsets.all(SolvoSpacing.s20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SolvoSpacing.s16,
          children: [
            if (title != null || trailing != null)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: SolvoSpacing.s12,
                runSpacing: SolvoSpacing.s12,
                children: [
                  if (title != null)
                    Semantics(
                      header: true,
                      child: Text(title, style: context.textTheme.titleLarge),
                    ),
                  ?trailing,
                ],
              ),
            Flexible(child: child),
          ],
        ),
      ),
    );
  }
}
