import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/app/app.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_test_utils/solvo_test_utils.dart';

import 'utils/tester_extension.dart';

// Kept at the root of test/ so golden paths resolve the same way whether the
// file runs alone or through solvo_test_optimizer's single entry point.

/// Links that open a page with a result, by the name of its goldens.
const _pages = {
  'home': '/',
  'polynomial': '/polynomials?c=1;-2;-5;6',
  'nonlinear': '/nonlinear?f=cos(x)-x&method=newton&a=2&tol=1e-10&n=50',
  'system': '/systems?size=2&cells=4;1;5;1;3;4&method=gauss',
  'matrix': '/matrices?size=2&cells=4;1;1;3',
  'integral': '/integrals?f=x*sin(x)&a=0&b=pi&rule=simpson&n=32',
};

/// One width for each layout, with room for the whole page: in narrow windows
/// the results are below the form.
const _windows = {
  'phone': Size(390, 2200),
  'tablet': Size(834, 2000),
  'desktop': Size(1440, 1600),
};

/// What the home page shows, in the same format as the real calculations.
const _history = [
  HistoryEntry(
    tool: 'polynomial',
    input: 'x³ - 2x² - 5x + 6 = 0',
    result: '-2, 1, 3',
  ),
  HistoryEntry(
    tool: 'matrix',
    input: '[4, 1; 1, 3]',
    result: 'det = 11',
  ),
  HistoryEntry(
    tool: 'integral',
    input: '∫ x·sin(x) dx, [0, π]',
    result: '≈ 3.1415926536',
  ),
];

void main() {
  Future<void> pumpPage(
    WidgetTester tester, {
    required String location,
    required Size window,
  }) async {
    final storage = MemoryStorage();
    final repository = HistoryRepository(
      storage: storage,
      onSaveError: Error.throwWithStackTrace,
    );
    for (final entry in _history) {
      await repository.add(entry);
    }
    await repository.close();

    tester.setWindowSize(window);
    await tester.pumpSolvoApp(location: location, storage: storage);
  }

  /// Adds functions with the field for the new one or, on phones and
  /// tablets, in the panel, which stays open.
  Future<void> addFunctions(WidgetTester tester, List<String> texts) async {
    final hasPanel = find.byType(FunctionsButton).evaluate().isNotEmpty;
    if (hasPanel) {
      await tester.tap(find.byType(FunctionsButton));
      await tester.pumpAndSettle();
    }

    for (final (index, text) in texts.indexed) {
      // The panel opens with an empty function.
      if (hasPanel && index > 0) {
        await tester.tap(find.text(tester.l10n.plotAddActionShort));
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byType(TextField).last, text);
      await tester.pump();
      if (!hasPanel) {
        await tester.tap(find.text(tester.l10n.plotAddAction));
      }
      await tester.pumpAndSettle();
    }

    // The cursor of a focused field blinks.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
  }

  Future<void> expectGolden(WidgetTester tester, String name) async {
    await tester.loadSvgPictures();

    await expectLater(
      find.byType(SolvoAppView),
      matchesGoldenFile('golden/$name.png'),
    );
  }

  group('SolvoAppView goldens', () {
    for (final MapEntry(key: windowName, value: window) in _windows.entries) {
      for (final MapEntry(key: page, value: location) in _pages.entries) {
        testWidgets('$page on a $windowName', (tester) async {
          await pumpPage(tester, location: location, window: window);

          await expectGolden(tester, '${page}_$windowName');
        });
      }

      testWidgets('plot on a $windowName', (tester) async {
        await pumpPage(tester, location: '/plot', window: window);
        await addFunctions(tester, const ['x^2 - 3', 'sin(x)']);
        final done = find.text(tester.l10n.plotDoneAction);
        if (done.evaluate().isNotEmpty) {
          await tester.tap(done);
          await tester.pumpAndSettle();
        }

        await expectGolden(tester, 'plot_$windowName');
      });
    }

    for (final (name, window) in [
      ('phone', phoneSize),
      ('tablet', tabletSize),
    ]) {
      testWidgets('plot with the functions open on a $name', (tester) async {
        await pumpPage(tester, location: '/plot', window: window);
        await addFunctions(tester, const ['x^2 - 3', 'sin(x)', 'x']);

        await expectGolden(tester, 'plot_${name}_functions');
      });
    }

    for (final page in const ['home', 'integral']) {
      testWidgets('$page in dark mode', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        addTearDown(
          tester.platformDispatcher.clearPlatformBrightnessTestValue,
        );
        await pumpPage(
          tester,
          location: _pages[page]!,
          window: _windows['desktop']!,
        );

        await expectGolden(tester, '${page}_desktop_dark');
      });
    }

    testWidgets('polynomial with large text on a phone', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpPage(
        tester,
        location: _pages['polynomial']!,
        window: _windows['phone']!,
      );

      await expectGolden(tester, 'polynomial_phone_large_text');
    });
  });
}
