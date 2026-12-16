# My portfolio website 🧑🏽‍💻

[![Language](https://img.shields.io/badge/language-dart-blue)](https://dart.dev/) [![framework](https://img.shields.io/badge/framework-jaspr-9cf)](https://jaspr.site/) ![platform](https://img.shields.io/badge/platform-web-blue)

The source of [spioc999.github.io](https://spioc999.github.io/): a static site built with [Jaspr](https://jaspr.site/) and `jaspr_content`. It was a Flutter web app until v1.5.1; the last Flutter version is the tag `flutter-final`.

## What it is

The build writes two finished HTML pages, `/` (English) and `/it/` (Italian), linked with `hreflang`. Each is a single page: a short hero, then `#about`, `#experience`, `#projects`, `#skills` and `#education` in that order. The theme is dark unless the visitor picks light with the switch; a link in the bar switches language. The text is in the HTML, so it works without JavaScript and search engines can index both languages.

JavaScript runs for four things only:

*   an inline script in `<head>` that applies the saved theme before the first paint (it also reads the old Flutter app's `flutter.themeMode` key),
*   `web/theme.js`, the light/dark switch,
*   `web/motion.js`, the motion layer (it also marks the current section in the nav): the portrait is a medal (it turns over once by itself, then on click, to a second photo; a light keeps orbiting it), the portrait tilts under the pointer, a soft backlight follows the pointer across the whole page, project cards, skill chips and hobby tiles light up the same way, the hobby scenes (stick figures) loop in CSS, the background deepens while you scroll, and sections fade in once. The name only animates on entrance. The motion respects `prefers-reduced-motion` (the medal still turns over, without turning), and the pointer effects only run with a mouse. Its maths is tested with `node --test test/`,
*   two Jaspr `@client` components. `Birthday` (`lib/components/birthday.dart`) recomputes the age in the visitor's browser; `BirthdayButton` (`birthday_button.dart`) shows, on 20 October, a button under the name that starts CSS confetti.

## Run it

The project needs **Dart 3.13.7**: stable Jaspr 0.23 does not resolve on Dart 3.14 or later (the pin is lifted when Jaspr 0.24 is stable). With [mise](https://mise.jdx.dev/):

```sh
mise install                                   # Dart 3.13.7, from mise.toml
dart pub get
dart pub global activate jaspr_cli 0.23.5
dart pub global run jaspr_cli:jaspr serve      # dev server with hot reload
dart pub global run jaspr_cli:jaspr build      # static site in build/jaspr/
dart test                                      # content and logic tests
node --test test/*.test.mjs                              # motion maths tests
```

To add the `jaspr` command to your path, run `dart pub global activate jaspr_cli 0.23.5` and add `~/.pub-cache/bin` to `PATH`.

## Content

*   `content/index.md` (English) and `content/it/index.md` (Italian): page metadata (`title`, `description`, `lang`) and the three section headings. The sections are Dart components used as tags, for example `<Experiences/>`.
*   `content/_data/profile.yaml`: everything that does not change with the language (links, dates, images, icons).
*   `content/_data/en.yaml`, `content/_data/it.yaml`: all translated text, keyed by the same `id`s as `profile.yaml`.

`dart test` fails when the two language files have different keys or when an `id` in `profile.yaml` has no text in a language.

## Project structure 🏛️

*   `lib/main.server.dart`, `lib/main.client.dart`: the entrypoints (build time and browser).
*   `lib/layout/portfolio_layout.dart`: the page head (canonical, `hreflang`, icons, theme script), navigation, hero and footer.
*   `lib/components/`: the section components (`sections.dart`), the two client components, and shared helpers (`data.dart`).
*   `lib/content/`: pure Dart logic with tests (`format_period.dart`, `birthday_info.dart`).
*   `web/`: files copied unchanged into the site: `styles.css`, `theme.js`, `404.html`, fonts, images, icons and the manifest.
*   `.github/workflows/build_and_deploy.yml`: builds on every push and pull request; on `main` it also deploys to GitHub Pages. A third job creates a tag and release when `version` in `pubspec.yaml` is new.

## Deploy and releases

Pushing to `main` builds the site and publishes the whole `build/jaspr/` folder with GitHub Pages, so no old files stay behind. To get a tag and a GitHub release, bump `version` in `pubspec.yaml` (for example `2.0.1`); without a bump the deploy still runs and the release step is skipped.
