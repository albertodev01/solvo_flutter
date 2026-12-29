import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template history_list}
/// The most recent calculations, or a short message when there are none.
///
/// Each one has its position, starting from 1, and a button that opens it.
/// {@endtemplate}
class HistoryList extends StatelessWidget {
  /// {@macro history_list}
  const new({
    required this.items,
    required this.onOpened,
    super.key,
  });

  /// The calculations, from the newest to the oldest.
  final List<HistoryItem> items;

  /// Called with the calculation whose button is tapped.
  final ValueChanged<HistoryItem> onOpened;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return SolvoSectionCard(
        child: Text(
          context.l10n.homeHistoryEmpty,
          style: context.textTheme.bodyMedium,
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: SolvoBorderRadius.r16,
      ),
      child: Padding(
        padding: const EdgeInsets.all(SolvoSpacing.s8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items.indexed.expand((entry) {
            final (index, item) = entry;

            return [
              if (index > 0) const _RowDivider(),
              _HistoryRow(
                number: index + 1,
                item: item,
                onOpened: () => onOpened(item),
              ),
            ];
          }).toList(),
        ),
      ),
    );
  }
}

/// A line between two rows, as wide as their content.
class _RowDivider extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: SolvoSpacing.s8,
      indent: SolvoSpacing.s12,
      endIndent: SolvoSpacing.s12,
      color: context.colors.border,
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const new({
    required this.number,
    required this.item,
    required this.onOpened,
  });

  final int number;
  final HistoryItem item;
  final VoidCallback onOpened;

  @override
  Widget build(BuildContext context) {
    return _HoverHighlight(
      child: Row(
        spacing: SolvoSpacing.s24,
        children: [
          Expanded(
            child: MergeSemantics(
              child: Row(
                spacing: SolvoSpacing.s24,
                children: [
                  _RowNumber(number: number),
                  Expanded(
                    child: _HistoryTexts(item: item),
                  ),
                ],
              ),
            ),
          ),
          _OpenButton(
            tool: item.tool,
            onPressed: onOpened,
          ),
        ],
      ),
    );
  }
}

/// Changes the background of a row while the mouse is over it.
///
/// It isn't an [InkWell] because the row can't be tapped: only its button can.
class _HoverHighlight extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_HoverHighlight> createState() => _HoverHighlightState();
}

class _HoverHighlightState extends State<_HoverHighlight> {
  var _isHovered = false;

  void _setHovered({required bool isHovered}) {
    setState(() => _isHovered = isHovered);
  }

  @override
  Widget build(BuildContext context) {
    final highlight = context.colors.surfaceMuted;

    return MouseRegion(
      onEnter: (_) => _setHovered(isHovered: true),
      onExit: (_) => _setHovered(isHovered: false),
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : SolvoDurations.fast,
        curve: SolvoCurves.standard,
        padding: const EdgeInsets.symmetric(
          horizontal: SolvoSpacing.s12,
          vertical: SolvoSpacing.s8,
        ),
        decoration: BoxDecoration(
          color: _isHovered ? highlight : highlight.withValues(alpha: 0),
          borderRadius: SolvoBorderRadius.r12,
        ),
        child: widget.child,
      ),
    );
  }
}

/// The place of a calculation in the history.
class _RowNumber extends StatelessWidget {
  const new({required this.number});

  final int number;

  /// Enough for two digits, so that the texts of every row are aligned.
  static const _minWidth = 20.0;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: MediaQuery.textScalerOf(context).scale(_minWidth),
      ),
      child: Text(
        '$number',
        textAlign: TextAlign.end,
        style: context.textTheme.titleSmall?.copyWith(
          color: context.colors.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// The input, the tool and the result.
///
/// The result is beside the others or, when there isn't enough room, on the
/// line of the tool, so that the input has the whole width.
class _HistoryTexts extends StatelessWidget {
  const new({required this.item});

  final HistoryItem item;

  static const _maxLines = 2;

  /// The smallest width with the result beside the input, for texts of the
  /// default size.
  static const _wideMinWidth = 360.0;

  /// The part of the width that the result can take beside the input. It comes
  /// first because a number split on two lines is hard to read, unlike the
  /// input.
  static const _maxResultFraction = 0.6;

  @override
  Widget build(BuildContext context) {
    final HistoryItem(:tool, :entry) = item;
    final textTheme = context.textTheme;
    final valueStyle = textTheme.titleSmall?.copyWith(
      color: context.colors.textHeading,
      fontWeight: FontWeight.w800,
    );
    final wideMinWidth = MediaQuery.textScalerOf(context).scale(_wideMinWidth);

    final input = Text(
      entry.input,
      maxLines: _maxLines,
      overflow: TextOverflow.ellipsis,
      style: valueStyle,
    );
    final toolName = Text(
      tool.label(context.l10n),
      style: textTheme.bodyMedium,
    );
    final result = Text(
      entry.result,
      maxLines: _maxLines,
      overflow: TextOverflow.ellipsis,
      style: valueStyle,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < wideMinWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SolvoSpacing.s4,
            children: [
              input,
              // Results too long for the line of the tool go below it.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: SolvoSpacing.s12,
                children: [toolName, result],
              ),
            ],
          );
        }

        return Row(
          spacing: SolvoSpacing.s16,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [input, toolName],
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * _maxResultFraction,
              ),
              child: DefaultTextStyle.merge(
                textAlign: TextAlign.end,
                child: result,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OpenButton extends StatelessWidget {
  const new({
    required this.tool,
    required this.onPressed,
  });

  final AppDestination tool;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return IconButton(
      icon: const Icon(Icons.arrow_forward_rounded),
      tooltip: l10n.homeHistoryOpenAction(tool.label(l10n)),
      style: IconButton.styleFrom(
        backgroundColor: colors.accentMuted,
        foregroundColor: colors.onAccentMuted,
      ),
      onPressed: onPressed,
    );
  }
}
