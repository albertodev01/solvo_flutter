import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';

/// Extension methods on [AppLocalizations].
extension AppLocalizationsExtension on AppLocalizations {
  /// The localized names of the buttons of a graph.
  EquationsGraphTooltips get graphTooltips {
    return EquationsGraphTooltips(
      reset: graphResetAction,
      zoomIn: graphZoomInAction,
      zoomOut: graphZoomOutAction,
    );
  }
}
