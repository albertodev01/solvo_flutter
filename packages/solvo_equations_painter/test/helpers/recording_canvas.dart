import 'dart:ui';

/// A [Canvas] that records the calls the painters in this package make.
///
/// Any other call fails the test with a [NoSuchMethodError].
class RecordingCanvas implements Canvas {
  final lines = <(Offset, Offset, Paint)>[];
  final rects = <Rect>[];
  final paths = <(Path, Paint)>[];
  final circles = <(Offset, double, Paint)>[];
  final roundedRects = <(RRect, Paint)>[];
  final paragraphs = <Offset>[];
  final clips = <Rect>[];
  var saves = 0;
  var restores = 0;

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) =>
      lines.add((p1, p2, paint));

  @override
  void drawRect(Rect rect, Paint paint) => rects.add(rect);

  @override
  void drawPath(Path path, Paint paint) => paths.add((path, paint));

  @override
  void drawCircle(Offset c, double radius, Paint paint) =>
      circles.add((c, radius, paint));

  @override
  void drawRRect(RRect rrect, Paint paint) => roundedRects.add((rrect, paint));

  @override
  void drawParagraph(Paragraph paragraph, Offset offset) =>
      paragraphs.add(offset);

  @override
  void clipRect(
    Rect rect, {
    ClipOp clipOp = ClipOp.intersect,
    bool doAntiAlias = true,
  }) => clips.add(rect);

  @override
  void save() => saves++;

  @override
  void restore() => restores++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The total length of every contour of [path].
double pathLength(Path path) {
  return path.computeMetrics().fold(0, (sum, metric) => sum + metric.length);
}
