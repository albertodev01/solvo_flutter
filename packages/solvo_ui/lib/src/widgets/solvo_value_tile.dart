import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/extensions/build_context_theme.dart';
import 'package:solvo_ui/src/tokens/solvo_radius.dart';
import 'package:solvo_ui/src/tokens/solvo_spacing.dart';

/// {@template solvo_value_tile_size}
/// How large the value of a [SolvoValueTile] is.
/// {@endtemplate}
enum SolvoValueTileSize {
  /// For values in a dense grid, or on a phone.
  small(22),

  /// For a grid of properties.
  medium(30),

  /// For the main results of a page.
  large(40);

  /// {@macro solvo_value_tile_size}
  new(this.fontSize);

  /// The font size of the value.
  final double fontSize;
}

/// {@template solvo_value_tile}
/// A computed value with a label, such as a root or a determinant.
///
/// The value always stays on one line, and shrinks when it is too long for
/// the tile. Set [highlighted] on the one result that matters most.
///
/// ```dart
/// const SolvoValueTile(
///   label: 'x₁',
///   value: '-2',
///   size: SolvoValueTileSize.large,
/// )
/// ```
/// {@endtemplate}
class SolvoValueTile extends StatelessWidget {
  /// {@macro solvo_value_tile}
  const new({
    required this.label,
    required this.value,
    this.size = SolvoValueTileSize.small,
    this.highlighted = false,
    super.key,
  });

  /// What the value is.
  final String label;

  /// The value, already formatted.
  final String value;

  /// {@macro solvo_value_tile_size}
  final SolvoValueTileSize size;

  /// Whether the tile has a contrasting fill, to stand out from the others.
  final bool highlighted;

  static const _lineHeight = 1.1;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    final scaler = MediaQuery.textScalerOf(context);
    final boxHeight = scaler.scale(size.fontSize) * _lineHeight;

    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: highlighted ? colors.inverseSurface : colors.background,
          borderRadius: SolvoBorderRadius.r12,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SolvoSpacing.s16,
            vertical: SolvoSpacing.s12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: SolvoSpacing.s4,
            children: [
              Text(
                label,
                style: textTheme.titleSmall?.copyWith(
                  color: highlighted
                      ? colors.onInverseSurfaceMuted
                      : colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(
                height: boxHeight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: textTheme.headlineSmall?.copyWith(
                      color: highlighted
                          ? colors.onInverseSurface
                          : colors.textHeading,
                      fontSize: size.fontSize,
                      height: _lineHeight,
                      fontWeight: FontWeight.w900,
                      fontFeatures: const [
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
