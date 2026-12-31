import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Extension methods on [AppLocalizations] for what the user types.
extension InputErrorExtension on AppLocalizations {
  /// Says what is wrong with [text], which couldn't be read.
  ///
  /// It is [otherwise], unless the reason is a comma that could separate either
  /// the thousands or the decimals: the user may think that the number is
  /// valid.
  String inputErrorOf(String text, {required String otherwise}) {
    return text.hasAmbiguousComma ? ambiguousCommaError : otherwise;
  }

  /// Like [inputErrorOf], for the message about all the [texts] that couldn't
  /// be read.
  String inputMessageOf(Iterable<String> texts, {required String otherwise}) {
    return texts.any((text) => text.hasAmbiguousComma)
        ? ambiguousCommaMessage
        : otherwise;
  }
}
