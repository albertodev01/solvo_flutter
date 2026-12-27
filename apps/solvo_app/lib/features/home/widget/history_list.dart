import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template history_list}
/// The most recent calculations, or a short message when there are none.
/// {@endtemplate}
class HistoryList extends StatelessWidget {
  /// {@macro history_list}
  const new({
    required this.items,
    super.key,
  });

  /// The calculations, from the newest to the oldest.
  final List<HistoryItem> items;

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

    return SolvoSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SolvoSpacing.s16,
        children: items.map((item) => _HistoryRow(item: item)).toList(),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const new({required this.item});

  final HistoryItem item;

  static const _maxLines = 2;

  @override
  Widget build(BuildContext context) {
    final HistoryItem(:tool, :entry) = item;
    final textTheme = context.textTheme;
    final valueStyle = textTheme.titleSmall?.copyWith(
      color: context.colors.textHeading,
      fontWeight: FontWeight.w800,
    );

    return MergeSemantics(
      child: Row(
        spacing: SolvoSpacing.s16,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.input,
                  maxLines: _maxLines,
                  overflow: TextOverflow.ellipsis,
                  style: valueStyle,
                ),
                Text(
                  tool.label(context.l10n),
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              entry.result,
              maxLines: _maxLines,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: valueStyle,
            ),
          ),
        ],
      ),
    );
  }
}
