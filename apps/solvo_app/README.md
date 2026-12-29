# Solvo

The Solvo application runs on Android, iOS, macOS, Windows and the web. It is made to solve equations and systems, plot functions, analyse matrices and evaluate integrals. Run it from this folder with:

```bash
fvm flutter run
```

## Structure

The code in `lib/` has three layers, and each imports only the ones after it:

- `app/`: puts the application together, with the router and the navigation around every page.
- `features/`: the home page and the six tools (`polynomial`, `nonlinear`, `system`, `plot`, `matrix` and `integral`). Each has its own folder, with a barrel file that exports its content, and never imports another one.
- `core/`: what the features share, such as the theme bloc, the layout of the pages, the graphs and the matrices.

Run `fvm dart run tools/import_checks.dart` from the root of the repository to check the imports.

The user interface is built with the components of [`solvo_ui`](../../packages/solvo_ui/README.md).

## Languages

The application is in English and Italian. It follows the language of the device and falls back to English. To add or change a string:

 1. Edit the ARB files in `lib/l10n/arb/`, keeping the keys sorted
 2. Run `fvm flutter gen-l10n` from this folder
 3. Read the string with `context.l10n`

A new language must also be added to `CFBundleLocalizations` in the `Info.plist` files of iOS and macOS.
