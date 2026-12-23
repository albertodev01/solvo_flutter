# Solvo

The Solvo application runs on Android, iOS, macOS, Windows and the web. It is made to solve equations and systems, plot functions, analyse matrices and evaluate integrals. Run it from this folder with:

```bash
fvm flutter run
```

## Structure

Each feature has its own folder in `lib/features/`, with a barrel file that exports its content:

- `app/`: the router, the navigation around every page, the theme bloc and the widgets shared by the tools.
- `home/`: the home page, with the list of tools and the most recent calculations.

The user interface is built with the components of [`solvo_ui`](../../packages/solvo_ui/README.md).

## Languages

The application is in English and Italian. It follows the language of the device and falls back to English. To add or change a string:

 1. Edit the ARB files in `lib/l10n/arb/`, keeping the keys sorted
 2. Run `fvm flutter gen-l10n` from this folder
 3. Read the string with `context.l10n`

A new language must also be added to `CFBundleLocalizations` in the `Info.plist` files of iOS and macOS.
