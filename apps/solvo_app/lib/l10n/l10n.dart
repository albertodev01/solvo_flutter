import 'package:flutter/widgets.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';

/// Extension method for reading the localized strings from a [BuildContext].
extension AppLocalizationsX on BuildContext {
  /// The strings in the current language.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
