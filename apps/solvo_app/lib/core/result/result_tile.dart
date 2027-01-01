import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template result_tile}
/// One of the results in a list, on one line, such as `x₁ = 2`.
///
/// It shrinks when it is too long.
/// {@endtemplate}
class ResultTile extends StatelessWidget {
  /// {@macro result_tile}
  const new({
    required this.text,
    this.trailing,
    super.key,
  });

  /// The result, already formatted.
  final String text;

  /// A widget at the end of the line, with something to know about the result.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return _Tile(
      child: Row(
        spacing: SolvoSpacing.s12,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                text,
                maxLines: 1,
                style: _Tile.valueStyleOf(context),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// {@template property_tile}
/// A property of the results with its name, on as many lines as it needs.
/// {@endtemplate}
class PropertyTile extends StatelessWidget {
  /// {@macro property_tile}
  const new({
    required this.label,
    required this.value,
    super.key,
  });

  /// The name of the property.
  final String label;

  /// The value, already formatted.
  final String value;

  @override
  Widget build(BuildContext context) {
    return _Tile(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: SolvoSpacing.s4,
        children: [
          SolvoFieldLabel(label),
          Text(value, style: _Tile.valueStyleOf(context)),
        ],
      ),
    );
  }
}

/// The background of the tiles.
class _Tile extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  /// The style of the values.
  static TextStyle? valueStyleOf(BuildContext context) {
    return context.textTheme.titleMedium?.copyWith(
      color: context.colors.textHeading,
      fontSize: SolvoFontSizes.f18,
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.background,
          borderRadius: SolvoBorderRadius.r12,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SolvoSpacing.s16,
            vertical: SolvoSpacing.s12,
          ),
          child: child,
        ),
      ),
    );
  }
}
