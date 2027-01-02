# Solvo UI

This is the component library of the Solvo monorepo and implements its design system. All exported widgets are inside the `lib/src/widgets/` folder and the token definitions are inside `lib/src/tokens/`. If you want to see a preview of the current components and the design system status, visit this repository's GitHub Pages website or run the Showcase application (at `example/`) using `fvm flutter run -d chrome`.

> When a Pull Request that changes `packages/solvo_ui` is merged into `main`, a Flutter web build of the Showcase application (`packages/solvo_ui/example`) is generated and deployed to [GitHub Pages](https://albertodev01.github.io/solvo_flutter/showcase/). This is useful for checking our design system and component library from a web browser, without having to download or install anything.

The default font for our component library is `Nunito`. We define some extensions on `BuildContext` to dynamically access the design tokens from anywhere in the widget tree.

## Tokens and themes

Design tokens are the primitive values that make up the visual language of the design system. They are defined in `lib/src/tokens/` and include:

- **`SolvoPalette`** — the raw color palette (sand, stone, sage, gold, terracotta and a few accents). Widgets should not use it directly: read the semantic roles of `SolvoColors` instead.
- **`SolvoSpacing`** — spacing constants (`s2` to `s64`) used for padding, margins, and gaps.
- **`SolvoFontSizes`** — font sizes (`f12` to `f26`) for texts that need another size than the one in the text theme.
- **`SolvoRadius`** — corner radii as plain `double`s (`r4` to `r24`, plus `rFull` for pills).
- **`SolvoBorderRadius`** — the same steps as ready-made `const` `BorderRadius` values.
- **`SolvoDurations`** — animation durations (`fast`, `medium`, `slow`).
- **`SolvoCurves`** — animation curves (`standard`, `emphasized`, `bounce`) to pair with the durations.

The theme lives in `lib/src/theme/`:

- **`SolvoColors`** — the semantic color roles (`background`, `surface`, `textHeading`, `inverseSurface`, `primary`, `accent`, `success`, `warning`, `error`, their `on*` and container variants, the tints behind icons, and so on), mapped onto `SolvoPalette` by `SolvoColors.light()` and `SolvoColors.dark()`. It is a `ThemeExtension`, so a palette change only touches those mappings.
- **`SolvoTheme`** — comes in a light (`SolvoTheme()`) and a dark (`SolvoTheme.dark()`) version. It maps `SolvoColors` onto a Material `ThemeData`: the `ColorScheme`, a Nunito `TextTheme`, and themes for buttons, dialogs, cards, switches, progress indicators and snack bars, so stock Material widgets match the design system without per-widget styling. Use `SolvoTheme.fontFamily`, `SolvoTheme.fontFamilyFallback` and `SolvoTheme.fontPackage` when building a `TextStyle` by hand.
- **`SolvoIcons`** — the catalog of bundled SVG icons (the logo, one icon per tool, and the navigation icons); call `toWidget()` to render one. Line icons follow the ambient `IconTheme` unless you pass a `color`.

Pass both themes to `MaterialApp` once, at the root of the app. It follows the system setting unless you also set `themeMode`:

```dart
MaterialApp(
  theme: const SolvoTheme().toThemeData(),
  darkTheme: const SolvoTheme.dark().toThemeData(),
  home: const MyHome(),
);
```

The `BuildContext` extensions in `lib/src/extensions/` then give quick access to the theme from anywhere in the widget tree: `context.colors` for the `SolvoColors` roles, `context.colorScheme` and `context.textTheme`. `context.colors` throws a `StateError` if the theme has no `SolvoColors` extension.
