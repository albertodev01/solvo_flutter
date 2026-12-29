import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui/tokens/solvo_palette.dart';

/// {@template tool_card}
/// A card on the home page that introduces a [tool] and opens it.
/// {@endtemplate}
class ToolCard extends StatelessWidget {
  /// {@macro tool_card}
  const new({
    required this.tool,
    required this.tint,
    required this.description,
    required this.compact,
    required this.onTap,
    super.key,
  });

  /// The tool to introduce.
  final AppDestination tool;

  /// The color behind the icon.
  final Color tint;

  /// What the tool does.
  final String description;

  /// Whether the card is on a phone: it is smaller and has no group name.
  final bool compact;

  /// Called when the card is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Semantics(
      container: true,
      button: true,
      child: Material(
        color: colors.surface,
        borderRadius: SolvoBorderRadius.r16,
        child: InkWell(
          onTap: onTap,
          borderRadius: SolvoBorderRadius.r16,
          focusColor: colors.accentMuted,
          child: Padding(
            padding: EdgeInsets.all(
              compact ? SolvoSpacing.s16 : SolvoSpacing.s20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SolvoSpacing.s12,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _TintedIcon(icon: tool.icon, tint: tint),
                    if (!compact) Eyebrow(tool.group.label(l10n)),
                  ],
                ),
                Text(
                  tool.label(l10n),
                  style: context.textTheme.titleMedium?.copyWith(
                    color: colors.textHeading,
                    fontSize: compact ? 16 : 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  description,
                  style: context.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TintedIcon extends StatelessWidget {
  const new({
    required this.icon,
    required this.tint,
  });

  final SolvoIcons icon;
  final Color tint;

  static const _size = 44.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint,
        borderRadius: SolvoBorderRadius.r12,
      ),
      child: icon.toWidget(
        size: const Size.square(SolvoSpacing.s24),
        color: SolvoPalette.stone800,
      ),
    );
  }
}
