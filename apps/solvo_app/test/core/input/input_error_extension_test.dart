import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/input/input.dart';
import 'package:solvo_app/l10n/generated/app_localizations_it.dart';

void main() {
  final l10n = AppLocalizationsIt();

  group('InputErrorExtension', () {
    test('explains the ambiguous comma of a text', () {
      expect(
        l10n.inputErrorOf('1,000', otherwise: 'other'),
        l10n.ambiguousCommaError,
      );
      expect(l10n.inputErrorOf('1,5x', otherwise: 'other'), 'other');
    });

    test('explains the ambiguous comma of any of the texts', () {
      expect(
        l10n.inputMessageOf(['foo', '1,000'], otherwise: 'other'),
        l10n.ambiguousCommaMessage,
      );
      expect(l10n.inputMessageOf(['foo', ''], otherwise: 'other'), 'other');
    });
  });
}
