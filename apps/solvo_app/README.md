# Solvo

Solvo solves equations and systems, plots functions, analyses matrices and evaluates integrals. It runs on **Android**, **iOS**, **macOS**, **Windows** and the **web**, with a light and a dark theme.

<div align="center">
<picture>
<source media="(prefers-color-scheme: dark)" srcset="../../.github/images/integral_desktop_dark.png" />
<img src="../../.github/images/integral_desktop.png" width="800px" alt="The integral of x·sin(x) from 0 to π on a desktop, with the results of the four rules and the area on the graph" />
</picture>
</div>

It has six tools:

| Tool | What it does |
|------|--------------|
| Polynomials | Finds the real and complex roots of polynomials up to degree 8, also with complex coefficients |
| Nonlinear | Finds a root of a function of x with 8 methods, such as Newton, Brent and bisection, and shows every step |
| Linear systems | Solves systems of up to 5 equations with direct methods (Gauss, LU and Cholesky) or iterative ones (Jacobi, Gauss–Seidel and SOR) |
| Function plot | Plots up to 8 functions on an interactive graph, and traces their points |
| Matrices | Calculates the determinant, rank, eigenvalues and inverse of matrices up to 5 x 5, and their LU, QR, Cholesky, SVD and eigen decompositions |
| Integrals | Evaluates definite integrals with the Simpson, midpoint, trapezoid and adaptive rules, and compares the results |

The home page keeps the 10 most recent calculations, to open them again.

<div align="center">
<picture>
<source media="(prefers-color-scheme: dark)" srcset="../../.github/images/plot_desktop_dark.png" />
<img src="../../.github/images/plot_desktop.png" width="800px" alt="The graph of x² - 3 and sin(x) on a desktop, beside the list of functions" />
</picture>
</div>

<div align="center">
<img src="../../.github/images/home_phone.png" width="250px" alt="The home page on a phone, with the six tools and the history" />
<img src="../../.github/images/nonlinear_phone.png" width="250px" alt="The root of cos(x) - x on a phone, found with the Newton method" />
</div>

Run it from this folder with:

```bash
fvm flutter run
```

## Structure

The code in `lib/` has three layers, and each imports only the ones after it:

- `app/`: puts the application together, with the router and the navigation around every page.
- `features/`: the home page and the six tools (`polynomial`, `nonlinear`, `system`, `plot`, `matrix` and `integral`). Each has its own folder, with a barrel file that exports its content, and never imports another one.
- `core/`: what the features share, such as the theme bloc, the layout of the pages, the graphs and the matrices.

The user interface is built with the components of [`solvo_ui`](../../packages/solvo_ui/README.md), which you can see in a web browser in its [showcase](https://albertodev01.github.io/solvo_flutter/showcase/).

## Languages

The application is in English and Italian. It follows the language of the device and falls back to English. To add or change a string:

 1. Edit the ARB files in `lib/l10n/arb/`, keeping the keys sorted
 2. Run `fvm flutter gen-l10n` from this folder
 3. Read the string with `context.l10n`

A new language must also be added to `CFBundleLocalizations` in the `Info.plist` files of iOS and macOS.

## Release

The version is in `pubspec.yaml`. Increase the number after the `+` for every upload to a store.

Build the web version with:

```bash
fvm flutter build web --wasm --no-web-resources-cdn
```

The last option serves the engine with the app, instead of loading it from Google.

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
