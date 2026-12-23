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
    required this.entries,
    super.key,
  });

  /// The calculations, from the newest to the oldest.
  ///
  /// Only the first [maxEntries] are shown.
  final List<HistoryEntry> entries;

  /// How many calculations are shown at most.
  static const maxEntries = 10;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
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
        children: entries
            .take(maxEntries)
            .map((entry) => _HistoryRow(entry: entry))
            .toList(),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const new({required this.entry});

  final HistoryEntry entry;

  static const _maxLines = 2;

  @override
  Widget build(BuildContext context) {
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
                  entry.tool.label(context.l10n),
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
