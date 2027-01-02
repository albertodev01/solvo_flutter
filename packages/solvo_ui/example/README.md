# Showcase application

A simple Flutter web application for showcasing Solvo UI's design system tokens and components. When a Pull Request that changes `packages/solvo_ui` is merged into `main`, a Flutter web build is generated and deployed to [GitHub Pages](https://albertodev01.github.io/solvo_flutter/showcase/). This is useful for checking our design system and component library from a web browser, without having to download or install anything. For adding a new showcase:

 1. Create a new widget inside `lib/src/widgets` and prefix it with "showcase" (such as `solvo_button_showcase.dart`)
 2. Add it to the `tabs` map inside `solvo_ui_example.dart`
 3. Add tests and make sure code coverage is 100%

You can run this application locally with `fvm flutter run -d chrome` or in VSCode under "Run and Debug".