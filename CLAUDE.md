# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Static portfolio site (EN at `/`, IT at `/it/`) built with Jaspr 0.23 + `jaspr_content`, deployed to GitHub Pages. `README.md` has the user-facing overview; this file covers what you need to change the code.

## Commands

Dart is pinned to **3.13.7** (`mise.toml`; stable Jaspr 0.23 does not resolve on Dart 3.14+). Run Dart through mise: `mise x -- dart ...`. The `jaspr` CLI is a global package.

```sh
mise x -- dart pub get
mise x -- dart pub global run jaspr_cli:jaspr serve   # dev server, hot reload, port 8080
mise x -- dart pub global run jaspr_cli:jaspr build   # static site in build/jaspr/
mise x -- dart analyze
mise x -- dart test                                   # all Dart tests
mise x -- dart test test/css_test.dart -n "print"     # one file / one test by name
node --test test/*.test.mjs                                     # tests for web/motion.js maths (CI runs this too)
```

- Run the node tests with the glob, not the directory: `node --test test/` works on Node 20 but fails on 22 and later, which is what CI uses.
- `jaspr build` starts a server on port 8080 and fails if `jaspr serve` (or anything else) holds that port. Stop the dev server before building.
- To check the built site like production (compression included): `npx serve build/jaspr -l 5055`, then Lighthouse against it. Targets: mobile Performance 90+, Accessibility/Best Practices/SEO 100, CLS 0, on both `/` and `/it/`.
- Pushing to `main` deploys; a new `version` in `pubspec.yaml` also creates a tag and release (see the workflow).

## Architecture

**Content is joined by `id`, not by position.** `content/index.md` and `content/it/index.md` hold page metadata and the `<h2 id="...">` headings, with Dart components as tags (`<Experiences/>`, `<Projects/>`, `<Skills/>`, ...). `content/_data/profile.yaml` has everything language-independent (links, dates, images, icons); `en.yaml` / `it.yaml` have all translated text under the same `id`s. `test/content_parity_test.dart` fails if the two language files differ in keys or if a `profile.yaml` id has no text. Adding a nav label or section title means touching both yaml files. `test/structure_test.dart` pins the section order (`about, experience, projects, skills, education`) in both markdown files.

**Server-side rendering only, two client components.** `lib/main.server.dart` builds the pages at build time; `lib/layout/portfolio_layout.dart` (`PortfolioLayout`) renders the `<head>`, sticky bar, hero and footer; `lib/components/sections.dart` renders each section from `Ctx` (the page's profile + translated text). `lib/components/data.dart` helpers read `web/icons/svg/*.svg` and `context.page`, so they are server-only. The only `@client` components are `Birthday` (age in the intro) and `BirthdayButton` (confetti button in the hero), in `lib/components/birthday*.dart`; do not import server helpers from them. Pure logic with tests lives in `lib/content/`.

**`web/` is copied into the site unchanged**: `styles.css`, `theme.js`, `motion.js`, `404.html`, fonts, images, icons, manifest. There is no CV any more. `404.html` and `manifest.json` duplicate palette values by hand.

**Theme and motion contract between Dart, CSS and JS:**
- The bar's theme control is a `role="switch"` (checked = dark) that stays `visibility: hidden` (`data-pending`) until `theme.js` sets its state; the language control looks like the theme switch (both codes, a `--mark` knob on the page's own) but is one real link to the other language. `motion.js` marks the nav link of the section being read with `aria-current` (also under reduced motion). Experience is grouped by company (`profile.yaml` `experiences` has `roles`; text is keyed by role id; a role may have no `description` or `locality`). Hobby tiles are inline SVG scenes in `web/icons/hobbies/<id>.svg`, looped by CSS only (inside the reduced-motion media block). The hero portrait is a medal: `button.medal` with a front and a back photo (`profile.yaml` `photo`), turned by a `.flipped` class on `.portrait` (it also turns once by itself at the start as a hint); its glow is one `::before` orbiting through the registered angle `--a`.
- The inline script in `portfolio_layout.dart` sets `data-theme` before first paint (saved `theme`, then the old Flutter app's `flutter.themeMode`, then `dark`). Dark values live in the plain `:root` block of `styles.css`; light only in `:root[data-theme="light"]`. The system colour scheme is deliberately ignored.
- The hero name is split into `.ch` letters at build time (`_letters` in the layout) with a visually hidden `.sr` copy for screen readers. The letters only animate on entrance (CSS `rise`); `web/motion.js` sets `--dive` on `<html>` for the scroll background, and adds `.pre`/`.in` to below-the-fold `.content > h2, .block` for one-time reveals. All of it is progressive enhancement: with no JS, or under `prefers-reduced-motion`, nothing is hidden or animated, and `@media print` forces everything visible in light ink.
- `motion.js` keeps its maths (`tilt`, `dive`, `spot`, `current`) as pure functions exported for `node --test`; DOM code sits behind `typeof document` checks.

## Things that bite

- Jaspr emits `<base href="/">`, so a bare `#id` link on `/it/` resolves to the English page. The layout builds nav and logo links as `<page path>#id`; keep doing that for any new in-page link.

- `test/contrast_test.dart` and `test/css_test.dart` read `web/styles.css` as text. The contrast test finds theme blocks by selector (`:root {` must be the first block and hold the dark tokens) and requires 4.5:1 for the text/background pairs it lists, including `--deep`. `css_test.dart` uses regexes on specific rules (print block, nav focus ring, mask fade, tile animations inside the reduced-motion media block, every `:hover` rule inside `@media (hover: hover)` so it does not stick after a tap); reformatting those rules can break the tests.
- The `dl-*` keyframes in `styles.css` (deadlift scene) and `web/icons/hobbies/training.svg` were generated from a small two-bone leg model, not written by hand; change the pose by regenerating both, not by editing single numbers.
- `--mark` (cobalt) is the primary colour and is text-safe; `--accent` is bright amber (`#ffb020`, dark text on it) in both themes; amber is never a text colour. Text links are underlined at rest and get a thick `--accent` underline on hover; controls (nav, language, social icons) get `--accent` behind `--on-accent` text. Use the token, not the hex.
- Fonts are a single Latin-subset Manrope variable file; Italian accents are covered, other scripts are not.
- `.superpowers/` and `.playwright-mcp/` are git-ignored scratch; do not commit them.
