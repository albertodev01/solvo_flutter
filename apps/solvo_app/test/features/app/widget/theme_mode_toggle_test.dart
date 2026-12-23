import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

class _MockAppThemeBloc extends MockBloc<AppThemeEvent, AppThemeState>
    implements AppThemeBloc;

void main() {
  late AppThemeBloc bloc;

  setUp(() => bloc = _MockAppThemeBloc());

  Future<void> pumpToggle(
    WidgetTester tester, {
    required ThemeMode themeMode,
    Brightness deviceBrightness = Brightness.light,
  }) {
    when(() => bloc.state).thenReturn(AppThemeState(themeMode: themeMode));
    tester.platformDispatcher.platformBrightnessTestValue = deviceBrightness;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    return tester.pumpWidget(
      TestMaterialApp(
        child: BlocProvider<AppThemeBloc>.value(
          value: bloc,
          child: const ThemeModeToggle(),
        ),
      ),
    );
  }

  bool isOn(WidgetTester tester) {
    return tester.widget<SolvoToggle>(find.byType(SolvoToggle)).value;
  }

  group('ThemeModeToggle', () {
    for (final (themeMode, opposite) in [
      (ThemeMode.light, ThemeMode.dark),
      (ThemeMode.dark, ThemeMode.light),
    ]) {
      testWidgets('switches from ${themeMode.name} to ${opposite.name}', (
        tester,
      ) async {
        await pumpToggle(tester, themeMode: themeMode);
        expect(isOn(tester), themeMode == ThemeMode.dark);

        await tester.tap(find.byType(SolvoToggle));

        verify(
          () => bloc.add(AppThemeModeChanged(themeMode: opposite)),
        ).called(1);
      });
    }

    testWidgets('shows the theme of the device when none was picked', (
      tester,
    ) async {
      for (final brightness in Brightness.values) {
        await pumpToggle(
          tester,
          themeMode: ThemeMode.system,
          deviceBrightness: brightness,
        );
        await tester.pumpAndSettle();

        expect(isOn(tester), brightness == Brightness.dark);
      }
    });

    testWidgets('has icons to look at and a label for screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpToggle(tester, themeMode: ThemeMode.dark);

      expect(find.byIcon(Icons.light_mode), findsOneWidget);
      expect(find.byIcon(Icons.dark_mode), findsOneWidget);
      expect(find.text(tester.l10n.darkMode), findsNothing);
      expect(find.bySemanticsLabel(tester.l10n.darkMode), findsOneWidget);

      handle.dispose();
    });
  });
}
