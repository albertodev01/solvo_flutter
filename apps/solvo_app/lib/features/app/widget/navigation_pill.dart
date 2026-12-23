import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template navigation_pill}
/// An item of the bottom bar or of the navigation rail. Shows [icon] inside a
/// pill with a short label below.
///
/// The background color is highlighted when [selected].
/// {@endtemplate}
class NavigationPill extends StatelessWidget {
  /// {@macro navigation_pill}
  const new({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  /// The icon inside the pill.
  final SolvoIcons icon;

  /// The name of the destination.
  final String label;

  /// Whether the destination is on screen.
  final bool selected;

  /// Called when the item is tapped.
  final VoidCallback onTap;

  static const _pillSize = Size(56, 32);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: SolvoBorderRadius.r12,
          focusColor: colors.accentMuted,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: SolvoSpacing.s4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: SolvoSpacing.s4,
              children: [
                Container(
                  width: _pillSize.width,
                  height: _pillSize.height,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? colors.inverseSurface : null,
                    borderRadius: SolvoBorderRadius.rFull,
                  ),
                  child: icon.toWidget(
                    size: const Size.square(SolvoSpacing.s20),
                    color: selected
                        ? colors.onInverseSurface
                        : colors.textPrimary,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: selected ? colors.textHeading : colors.textPrimary,
                    fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
