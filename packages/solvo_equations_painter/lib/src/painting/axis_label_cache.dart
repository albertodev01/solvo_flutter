import 'package:material_ui/material_ui.dart';

/// {@template axis_label_cache}
/// Keeps laid-out axis labels between frames.
///
/// Laying out text is the most expensive part of painting the grid. While
/// panning, almost every label on screen was already on screen in the
/// previous frame, so reusing its [TextPainter] skips nearly all layout work.
///
/// The cache keeps the [capacity] most recently used labels and disposes the
/// ones it drops. Call [dispose] when the cache is no longer needed.
/// {@endtemplate}
class AxisLabelCache {
  /// {@macro axis_label_cache}
  new({this.capacity = 128})
    : assert(capacity > 0, 'capacity must be positive');

  /// The most labels kept at once.
  final int capacity;

  final _painters = <(String, TextStyle, TextScaler), TextPainter>{};
  var _layoutCount = 0;

  /// How many labels are currently cached.
  int get length => _painters.length;

  /// How many labels have been laid out since the cache was created.
  ///
  /// A label that is reused from the cache doesn't count.
  int get layoutCount => _layoutCount;

  /// Returns a laid-out painter for [text] drawn with [style], scaled by
  /// [textScaler].
  TextPainter painterFor(String text, TextStyle style, TextScaler textScaler) {
    final key = (text, style, textScaler);
    final cached = _painters.remove(key);
    if (cached != null) {
      _painters[key] = cached;
      return cached;
    }

    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    _layoutCount++;
    _painters[key] = painter;

    if (_painters.length > capacity) {
      final oldest = _painters.keys.first;
      _painters.remove(oldest)?.dispose();
    }

    return painter;
  }

  /// Disposes every cached painter and empties the cache.
  void dispose() {
    for (final painter in _painters.values) {
      painter.dispose();
    }
    _painters.clear();
  }
}
