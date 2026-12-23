// Constants are canonicalized, which would hide a broken equality.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';

void main() {
  group('AppThemeModeChanged', () {
    test('supports value equality', () {
      expect(
        AppThemeModeChanged(themeMode: ThemeMode.dark),
        equals(AppThemeModeChanged(themeMode: ThemeMode.dark)),
      );
    });

    test('props are correct', () {
      expect(
        AppThemeModeChanged(themeMode: ThemeMode.dark).props,
        equals([ThemeMode.dark]),
      );
    });
  });
}
