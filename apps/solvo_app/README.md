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

The user interface is built with the components of [`solvo_ui`](../../packages/solvo_ui/README.md).

## Languages

The application is in English and Italian. It follows the language of the device and falls back to English. To add or change a string:

 1. Edit the ARB files in `lib/l10n/arb/`, keeping the keys sorted
 2. Run `fvm flutter gen-l10n` from this folder
 3. Read the string with `context.l10n`

A new language must also be added to `CFBundleLocalizations` in the `Info.plist` files of iOS and macOS.

## Release

The version is in `pubspec.yaml`. Increase the number after the `+` for every upload to a store.

Android releases are signed with your own key, which must never be in the repository. Without it, release builds use the debug key and the Play Store rejects them. To set it up:

 1. Create the key, and keep a backup of the file and its password:

    ```bash
    keytool -genkey -v -keystore ~/solvo-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
    ```

 2. Create `android/key.properties`, which git ignores:

    ```properties
    storeFile=/absolute/path/to/solvo-upload.jks
    storePassword=<password>
    keyAlias=upload
    keyPassword=<password>
    ```

 3. Run `fvm flutter build appbundle`

The icons of every platform are rendered from `packages/solvo_ui/assets/svg/logo.svg`: update them when the logo changes.
