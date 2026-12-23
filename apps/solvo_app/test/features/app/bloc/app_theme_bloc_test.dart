import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:solvo_app/features/app/app.dart';

class _MockStorage extends Mock implements Storage;

void main() {
  // Changing it would make every user lose the selected theme.
  const storageKey = 'app_theme';

  group('AppThemeBloc', () {
    late Storage storage;

    setUp(() {
      storage = _MockStorage();
      when(() => storage.read(any())).thenReturn(null);
      when(
        () => storage.write(any(), any<dynamic>()),
      ).thenAnswer((_) async {});
    });

    test('follows the device when nothing was saved', () {
      final bloc = AppThemeBloc(storage: storage);
      addTearDown(bloc.close);

      expect(bloc.state, const AppThemeState());
      verify(() => storage.read(storageKey)).called(1);
    });

    test('restores the saved theme', () {
      when(() => storage.read(storageKey)).thenReturn({'themeMode': 'dark'});
      final bloc = AppThemeBloc(storage: storage);
      addTearDown(bloc.close);

      expect(bloc.state, const AppThemeState(themeMode: ThemeMode.dark));
      verify(() => storage.read(storageKey)).called(1);
    });

    test('follows the device when the saved theme is not valid', () {
      when(() => storage.read(storageKey)).thenReturn({'themeMode': 'sepia'});
      final bloc = AppThemeBloc(storage: storage);
      addTearDown(bloc.close);

      expect(bloc.state, const AppThemeState());
      verify(() => storage.read(storageKey)).called(1);
    });

    blocTest<AppThemeBloc, AppThemeState>(
      'changes the theme and saves it',
      build: () => AppThemeBloc(storage: storage),
      act: (bloc) => bloc
        ..add(const AppThemeModeChanged(themeMode: ThemeMode.dark))
        ..add(const AppThemeModeChanged(themeMode: ThemeMode.light)),
      expect: () => const [
        AppThemeState(themeMode: ThemeMode.dark),
        AppThemeState(themeMode: ThemeMode.light),
      ],
      verify: (_) => verifyInOrder([
        () => storage.write(storageKey, {'themeMode': 'dark'}),
        () => storage.write(storageKey, {'themeMode': 'light'}),
      ]),
    );
  });
}
