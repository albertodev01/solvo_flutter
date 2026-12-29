import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/graph/graph.dart';
import 'package:solvo_app/l10n/generated/app_localizations_it.dart';

void main() {
  group('AppLocalizationsExtension', () {
    test('translates the buttons of a graph', () {
      final l10n = AppLocalizationsIt();
      final tooltips = l10n.graphTooltips;

      expect(tooltips.reset, l10n.graphResetAction);
      expect(tooltips.zoomIn, l10n.graphZoomInAction);
      expect(tooltips.zoomOut, l10n.graphZoomOutAction);
    });
  });
}
