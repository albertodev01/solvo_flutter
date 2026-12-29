import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_app/l10n/generated/app_localizations_en.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

void main() {
  final l10n = AppLocalizationsEn();

  group('RootFailureExtension', () {
    test('explains each failure differently', () {
      final messages = RootFailure.values.map((value) => value.message(l10n));

      expect(messages.toSet(), hasLength(RootFailure.values.length));
    });

    test('has a title for each failure', () {
      expect(RootFailure.values.map((value) => value.title(l10n)), [
        l10n.nonlinearSameSignTitle,
        l10n.nonlinearStoppedTitle,
        l10n.nonlinearNoRootTitle,
        l10n.nonlinearNoRootTitle,
      ]);
    });
  });
}
