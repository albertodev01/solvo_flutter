# Test examples

Canonical test code for this monorepo. The rules these illustrate are in
[../rules/writing-tests.md](../rules/writing-tests.md) — read this file when
you need a full worked example to copy.

## Widget test with a pump helper

A `pumpView` (or `pumpButton`, `pumpToggle`, etc.) function wraps the widget
in a `MaterialApp` with the project's theme. Put it at the top of `main`,
before the outermost `group`. In `solvo_app`, wrap the widget in
`TestMaterialApp` from `test/utils/` instead, which also has the strings, the
theme bloc and a `HistoryRepository`, empty unless you pass one.

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/theme/solvo_theme.dart';
import 'package:solvo_ui/widgets/solvo_toggle.dart';

void main() {
  Future<void> pumpToggle(
    WidgetTester tester,
    SolvoToggle toggle,
  ) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: Scaffold(body: Center(child: toggle)),
      ),
    );
  }

  group('SolvoToggle', () {
    testWidgets('reports the flipped value when tapped', (
      tester,
    ) async {
      final changes = <bool>[];
      await pumpToggle(
        tester,
        SolvoToggle(value: false, onChanged: changes.add),
      );

      await tester.tap(find.byType(SolvoToggle));

      expect(changes, [true]);
    });
  });
}
```

## Token / value-class test (no pump helper)

Simple data classes and tokens do not need `WidgetTester`. Test values,
equality, and `copyWith` as plain `test()` calls.

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_ui/tokens/solvo_spacing.dart';

void main() {
  group('SolvoSpacing', () {
    test('each token is named after its value', () {
      expect(SolvoSpacing.s2, 2);
      expect(SolvoSpacing.s4, 4);
      expect(SolvoSpacing.s8, 8);
    });
  });
}
```

## Equatable class test (copyWith + equality)

Used for theme data, color sets, bloc state, and anything that extends
`Equatable`.

```dart
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_ui/theme/solvo_colors.dart';
import 'package:solvo_ui/tokens/solvo_palette.dart';

void main() {
  const light = SolvoColors.light();
  const black = Color(0xFF000000);

  group('SolvoColors', () {
    test('copyWith without arguments keeps every role', () {
      expect(light.copyWith(), light);
    });

    test('copyWith replaces only the given role', () {
      final custom = light.copyWith(accent: black);

      expect(custom.accent, black);
      expect(custom.copyWith(accent: light.accent), light);
    });

    test('equal roles mean equal objects and hash codes', () {
      final copy = light.copyWith(accent: SolvoPalette.coral);

      expect(copy, light);
      expect(copy.hashCode, light.hashCode);
      expect(light.copyWith(accent: black), isNot(light));
    });
  });
}
```

## Bloc event tests

Put `// ignore_for_file: prefer_const_constructors` at the top. Test value
equality **and** `props` equality separately so canonicalization does not mask
bugs.

```dart
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/feature/bloc/feature_event.dart';

void main() {
  group('FeatureInitialized', () {
    test('supports value equality', () {
      expect(FeatureInitialized(), equals(FeatureInitialized()));
    });

    test('props are correct', () {
      expect(FeatureInitialized().props, <Object?>[]);
    });
  });

  group('FeatureItemSelected', () {
    test('supports value equality', () {
      expect(
        FeatureItemSelected(id: 'abc'),
        equals(FeatureItemSelected(id: 'abc')),
      );
    });

    test('props are correct', () {
      expect(
        FeatureItemSelected(id: 'abc').props,
        equals(['abc']),
      );
    });
  });
}
```

## Bloc state tests

Also `// ignore_for_file: prefer_const_constructors`. Test value equality,
`props`, and `copyWith` — both the no-argument case and the
every-field-replaced case.

```dart
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/feature/bloc/feature_state.dart';

void main() {
  group('FeatureState', () {
    test('supports value equality', () {
      expect(FeatureState(), equals(FeatureState()));
    });

    test('props are correct', () {
      expect(
        FeatureState(isLoading: true).props,
        equals([true]),
      );
    });

    test('copyWith without arguments returns an equal copy', () {
      expect(FeatureState().copyWith(), equals(FeatureState()));
    });

    test('copyWith replaces every field', () {
      final state = FeatureState().copyWith(isLoading: true);

      expect(state.isLoading, isTrue);
    });
  });
}
```
