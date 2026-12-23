// Constants are canonicalized, which would hide a broken equality.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';

void main() {
  group('AppThemeState', () {
    test('supports value equality', () {
      expect(AppThemeState(), equals(AppThemeState()));
    });

    test('props are correct', () {
      expect(
        AppThemeState(themeMode: ThemeMode.dark).props,
        equals([ThemeMode.dark]),
      );
    });

    test('follows the device by default', () {
      expect(AppThemeState().themeMode, ThemeMode.system);
    });

    test('copyWith without arguments returns an equal copy', () {
      final state = AppThemeState(themeMode: ThemeMode.dark);

      expect(state.copyWith(), equals(state));
    });

    test('copyWith replaces every field', () {
      final state = AppThemeState().copyWith(themeMode: ThemeMode.dark);

      expect(state.themeMode, ThemeMode.dark);
    });
  });
}
