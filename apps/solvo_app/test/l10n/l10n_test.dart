import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_app/l10n/l10n.dart';

import '../utils/test_material_app.dart';

void main() {
  Iterable<String> keysOf(String languageCode) {
    final file = File('lib/l10n/arb/app_$languageCode.arb');
    final arb = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

    return arb.keys.where((key) => !key.startsWith('@'));
  }

  group('l10n', () {
    test('supports English first, as the fallback, and Italian', () {
      expect(
        AppLocalizations.supportedLocales,
        const [Locale('en'), Locale('it')],
      );
    });

    test('every string is sorted and translated', () {
      final english = keysOf('en').toList();

      expect(english, english.toList()..sort());
      expect(keysOf('it'), english);
    });

    testWidgets('reads the strings of the current language', (tester) async {
      Future<String> homeTitleIn(String languageCode) async {
        late String title;
        await tester.pumpWidget(
          TestMaterialApp(
            locale: Locale(languageCode),
            child: Builder(
              builder: (context) {
                title = context.l10n.homeTitle;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        return title;
      }

      expect(await homeTitleIn('en'), 'What would you like to explore?');
      expect(await homeTitleIn('it'), 'Cosa vuoi esplorare?');
    });
  });
}
