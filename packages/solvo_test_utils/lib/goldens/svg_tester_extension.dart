import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

/// Extension method on [WidgetTester].
extension SvgTesterExtension on WidgetTester {
  /// Loads every [SvgPicture] on screen, then waits until they are drawn. If
  /// needed, call this before comparing a golden.
  Future<void> loadSvgPictures() async {
    final elements = elementList(find.byType(SvgPicture)).toList();
    for (final element in elements) {
      final picture = element.widget as SvgPicture;
      await runAsync(() => picture.bytesLoader.loadBytes(element));
    }
    await pumpAndSettle();
  }
}
