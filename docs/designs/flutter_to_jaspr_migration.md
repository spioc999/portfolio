# Port the Portfolio from Flutter Web to a Static Jaspr Site

*   **Author:** Simone Pio Caronia
*   **Status:** Proposed
*   **Date:** 2026-12-13

--------------------------------------------------------------------------------

## Overview

The portfolio at `https://spioc999.github.io/` is a Flutter web app. Before
showing any content, the browser downloads the Flutter engine and the compiled
app, then draws everything on a canvas. This design replaces it with a site
built with Jaspr (a Dart web framework) in static mode, using `jaspr_content`
for the page content. The build writes two finished HTML pages: `/` in English
and `/it/` in Italian. Both are single pages with anchored sections
(`#about`, `#experience`, `#education`). Version 1 keeps today's look and
features. A visual redesign is a later, separate step.

The site keeps its current URL. This repo is renamed to `spioc999.github.io`
and publishes through GitHub's Pages action, so the separate deploy repo and
its personal access token (PAT) go away.

## The Problem

1.  **Search engines see an almost empty page.** Today the HTML that the server
    sends has no text content: the name, bio, experience and education are drawn
    by JavaScript after load. Crawlers that do not run JavaScript index
    nothing, and crawlers that do run it index late and only in the language
    the app picks by default. The Italian content is never indexed, because the
    language switch only happens inside the app.
2.  **The first load is slow.** The visitor has to download and start the
    Flutter engine and app before the first word appears. For a page that only
    shows fixed text and images, most of that work is unnecessary.
3.  **The deploy is fragile.** CI copies the build into a second repo with
    `cp -r -f`, which never deletes old files, and it needs a PAT with write
    access to that repo.
4.  **The author wants to learn Jaspr.** This is a personal goal. It is
    constrained by goals 1 and 2: Jaspr browser code is used only where the page
    needs to run code in the visitor's browser.

The proposed fix: pre-render the content into HTML at build time, so the text is
in the page the server sends; ship JavaScript only for the parts that depend on
the visitor (theme choice, current date); and deploy the build output as the
whole site on each run.

## Goals

*   **G1. Content in the HTML.** `/` and `/it/` show all text, links and images
    with JavaScript turned off.
*   **G2. Both languages indexable.** Each page has its own `<html lang>`,
    translated `<title>` and meta description, a canonical URL, Open Graph
    tags, and `hreflang` links to the other page plus `x-default` pointing at
    `/`.
*   **G3. Measured improvement.** A Lighthouse baseline of the current Flutter
    site is recorded before cutover (mobile and desktop, one pinned Lighthouse
    version, median of 3 runs, JSON saved in the repo). After cutover, the
    median scores must meet all of these:
    *   SEO: at least 95 on both mobile and desktop.
    *   Performance: at least 90 on mobile and at least 95 on desktop, and
        never lower than the baseline.
    *   Accessibility: never lower than the baseline.
*   **G4. Feature parity with today's site.**
    *   English and Italian, switchable with a link between `/` and `/it/`.
    *   Light/dark theme toggle, with the visitor's saved choice kept and no
        wrong-theme flash on load.
    *   The age in the bio is right on every day of the year, and the birthday
        line and tap-to-play confetti appear only on the birthday (20 October),
        in the visitor's local time.
    *   The CV opens from a link (see G5 for the old URL).
    *   The rotating home photo and the avatar ring.
    *   A 404 page.
*   **G5. The old CV link keeps working.** The old
    `/assets/assets/pdfs/simone_pio_caronia_cv.pdf` URL still opens the PDF.
*   **G6. Returning visitors get the new site.** A browser that has the Flutter
    site cached shows the Jaspr site after at most one extra reload, and has no
    Flutter service worker left registered.
*   **G7. A deploy that replaces the whole site.** Every deploy publishes the
    complete build output, needs no PAT, and can be re-run without a version
    bump. Tagging and GitHub releases run in a separate job that only fires on a
    new version.
*   **G8. A cutover with a known rollback.** The repo rename and first deploy
    happen in one sitting, following a written runbook that includes the steps
    to undo it.
*   **G9. Learn Jaspr in a real component.** The birthday behaviour is a Jaspr
    `@client` component. It is the only Jaspr browser code on the site.

## Non-Goals

*   **Visual redesign.** Version 1 ports today's look: "visually equivalent in
    plain CSS", not pixel-identical to Flutter's layout quirks. The redesign is
    a separate later project.
*   **Custom domain.** The site stays at `spioc999.github.io`.
*   **Separate pages per section.** Sections stay anchors on one page per
    language.
*   **Client-side language switching or automatic language redirect.** The
    language is chosen by URL only. The Flutter app's saved `languageCode` is
    not migrated: a returning Italian visitor lands on `/` and uses the link.
*   **Porting the Flutter architecture.** MVVM base classes, get_it, Provider,
    interactors, services, routing observers, `shared_preferences` and the
    derry scripts are deleted, not rewritten.
*   **Redirects for old section URLs.** `/about`, `/experience` and
    `/education` are not redirected and show the 404 page. Decided by the
    author: Flutter deep links on GitHub Pages only worked through a `404.html`
    fallback, and Google indexes the site mostly as one URL, so little is lost.
*   **Analytics.** Lighthouse is the only success measure.
*   **Jaspr browser code for anything other than the birthday component.** The
    theme toggle, photo rotation and avatar ring use plain JS or CSS.

## Open Questions

*   **Q1. Does `jaspr_content` serve `content/it/index.md` at `/it/`?** The docs
    show one file per page under `content/`, which suggests it does, but no
    build has confirmed it. Check this first in implementation; if it fails,
    the fallback is a router with two routes that render the same layout.
*   **Q2. How big is the birthday component's JavaScript?** Any `@client`
    component ships the Jaspr browser runtime, compiled to JS. Its size is
    unknown. If it pushes mobile Performance below the G3 target, the learning
    goal (G9) and the speed goal (G3) conflict and the author has to choose.
*   **Q3. What does the live `spioc999.github.io` repo contain today?** Unknown:
    whether it has a `CNAME` file or leftover files from older builds. Inspect it before the cutover.
*   **Q4. How can the new workflow be tested before the rename?** Before the
    rename, this repo publishes at `/portfolio/`, which breaks root-absolute
    URLs. Either the base path is a build setting, or the dry run only checks
    that the build and upload steps pass.
*   **Q5. Jaspr details assumed by the Technical Plan, not yet checked in a
    build:** that files in `web/` are copied as-is into `build/jaspr/`
    (including `404.html` and the legacy `flutter_*.js` files); that a
    `@client` component's parameters are serialized into the page so the
    browser gets the date of birth; and the exact build command and output
    folder. Verify all three in the first implementation step.

## Critical User Journeys (CUJs)

### CUJ 1: A recruiter finds the site from a search

*   **Given**: the site is deployed and indexed.
*   **When**: someone searches for "Simone Pio Caronia" in English or in
    Italian.
*   **Then**: the result shows a translated title and description in the
    searcher's language, and clicking it opens `/` or `/it/` with the content
    visible before any JavaScript runs.

### CUJ 2: A returning visitor who had the Flutter site cached

*   **Given**: a browser that visited the Flutter site, with
    `flutter_service_worker.js` registered and the dark or light theme saved.
*   **When**: the visitor opens `https://spioc999.github.io/` after cutover.
*   **Then**: after at most one extra reload the Jaspr site shows, in the theme
    they had saved, and no Flutter service worker is still registered.

### CUJ 3: Someone follows the old CV link

*   **Given**: a link to `/assets/assets/pdfs/simone_pio_caronia_cv.pdf`, for
    example from an email or an old CV.
*   **When**: the visitor opens it.
*   **Then**: the PDF opens.

### CUJ 4: A visitor on the birthday

*   **Given**: the visitor's local date is 20 October.
*   **When**: they open `/` or `/it/`.
*   **Then**: the bio shows the current age, the birthday line appears, and
    tapping it plays the confetti. On any other day, the age is still current
    and neither the line nor the confetti code is loaded.

### CUJ 5: The author deploys a change

*   **Given**: a commit to `main` that does not change the version.
*   **When**: the workflow runs.
*   **Then**: the site is rebuilt and fully replaced; no tag or release is
    created. When the commit does change the version, a tag `v<version>` and a
    release are also created.

## Technical Plan (Architecture)

### Shape of the build

The project is a Jaspr app in `static` mode (`jaspr: mode: static` in
`pubspec.yaml`), run by `ContentApp` from `jaspr_content`. `jaspr build` runs
the app on the build machine, renders every page under `content/` to HTML, and
writes the result plus the files from `web/` into `build/jaspr/`. That folder is
the whole website. GitHub Pages serves it as plain files; nothing runs on a
server.

```text
 content/index.md ─┐        content/_data/*.yaml
 content/it/index.md┤              │
                    ▼              ▼
              ContentApp (build machine, Dart)
     MarkdownParser + Mustache + PortfolioLayout + custom tags
                    │
      ┌─────────────┼───────────────────────┐
      ▼             ▼                       ▼
  /index.html   /it/index.html     Birthday island JS (main.client.dart.js)
      │             │                       │
      └──── web/ (fonts, images, CV, icons, theme.js, legacy files) ──┘
                    │
                    ▼
            build/jaspr/  ──►  actions/upload-pages-artifact  ──►  GitHub Pages
```

### Content: where each kind of text lives

The split follows one rule: **prose is markdown, lists are YAML.**

*   **`content/index.md` and `content/it/index.md`** hold:
    *   Frontmatter: `title`, `description`, `image` (Open Graph), `lang`
        (`en` / `it`), `alternate` (the URL of the other language's page), and
        `layout: portfolio`.
    *   The body, in markdown: the bio intro, the project blurb, and any other
        free text. Each section starts with a heading that carries its anchor
        id (`#about`, `#experience`, `#education`).
    *   Custom tags where structured data goes: `<Birthday/>`,
        `<TechStack/>`, `<SoftSkills/>`, `<Hobbies/>`, `<Projects/>`,
        `<Certifications/>`, `<Experiences/>`, `<Education/>`, `<CvLink/>`,
        `<Contacts/>`.
*   **`content/_data/profile.yaml`** holds facts that do not change with
    language: name, initials, date of birth, contact links, photo paths, CV
    path, and for each experience and education entry its dates, URLs and logo
    path. Entries have a stable `id`.
*   **`content/_data/en.yaml` and `content/_data/it.yaml`** hold the translated
    text, keyed by the same `id`s: roles, places, working type, degree, grade,
    descriptions, section labels, and UI strings (theme toggle label, language
    link, 404 text, footer). Descriptions may contain markdown.

The two locale files must have exactly the same keys. A small Dart test
(`test/content_parity_test.dart`) loads both and fails the build if they
differ. This replaces the safety the ARB generator gave, because Mustache and
`page.data` lookups return nothing instead of failing when a key is missing.

### Rendering: the layout and the list components

*   **`PortfolioLayout`** (extends `PageLayoutBase`, matched by
    `layout: portfolio`) builds the full page:
    *   `<head>`: calls the base `buildHead` (title, description, Open Graph
        from frontmatter), then adds `<html lang>`, canonical,
        `hreflang="en"`, `hreflang="it"`, `hreflang="x-default"` (→ `/`), the
        favicon and manifest links, font preloads, and the inline theme
        script (see below).
    *   `<body>`: the navigation bar (anchor links, the theme toggle button,
        and a plain `<a>` to the other language), the hero (name, role,
        rotating photo, avatar), the markdown body, and the footer.
*   **List components** (`Experiences`, `Education`, `TechStack`, …) are
    server-only Jaspr components registered as `CustomComponent`s. Each reads
    `context.page.data['profile']` and `context.page.data[lang]`, joins entries
    by `id`, and renders the same markup structure the Flutter view shows today
    (logo, title, place, period, description). Markdown inside a description
    is converted to HTML at build time with the `markdown` package. Period
    formatting follows the current rule: show the month only when the start and
    end fall in the same year; an open end shows "present" / "presente".
*   All styling is plain CSS in `web/styles.css`, using CSS variables for the
    two themes and media queries for the mobile and desktop layouts. The goal
    is "visually equivalent", not a pixel copy.

### Browser behaviour (the only code that runs in the visitor's browser)

| Behaviour | Mechanism | JS shipped |
| --- | --- | --- |
| Theme on first paint | Inline `<script>` in `<head>`, before CSS paints. Reads `localStorage['flutter.themeMode']` (the Flutter app's key, JSON-encoded) or the new key `theme`, else `prefers-color-scheme`; sets `data-theme` on `<html>`. | ~300 bytes inline |
| Theme toggle | `web/theme.js` (`defer`): click flips `data-theme` and saves `theme` to localStorage. | < 1 KB |
| Rotating home photo | CSS keyframes cycling the two photos every 2 s; stopped under `prefers-reduced-motion`. | none |
| Avatar ring | CSS `conic-gradient` ring with a rotation animation; `:hover` / `:focus-visible` grows the avatar. | none |
| Language switch | Plain `<a>` to the other page's root (`/` ↔ `/it/`). The current `#anchor` is not kept; keeping it would need JS. | none |
| Age, birthday line, confetti | `Birthday` `@client` Jaspr component. | Jaspr runtime + component (size unknown, Q2) |

**The `Birthday` component.** The server renders it with the date of birth
passed as a component parameter (Jaspr serializes it into the page for the
client). On the server it outputs the age as of build day, so the HTML always
has a number. In the browser it recomputes the age from the visitor's local
date and, only if the date is 20 October, shows the birthday line. Tapping the
line inserts about 50 `<span>` elements with random colours, horizontal start
positions, delays and durations, animated by CSS keyframes (fall plus
rotation), and removes them on `animationend`. The confetti CSS is not in
`styles.css`: the component inserts it as a `<style>` element only on the
birthday. Under `prefers-reduced-motion` the confetti does not play. The component reads no `context.page`, because that
throws in the browser.

### Legacy files (shipped from `web/`, removed in a later release)

*   **`web/flutter_service_worker.js`**: the kill switch. On `install` it calls
    `skipWaiting()`; on `activate` it deletes every cache, calls
    `clients.claim()`, unregisters itself, and calls `navigate()` once on each
    open window. A query-string marker on the navigated URL stops a reload
    loop. It stays deployed for at least 12 months.
*   **`web/flutter_bootstrap.js` and `web/main.dart.js`**: stubs that
    unregister any service worker and reload once (same loop guard). They catch
    a cached Flutter `index.html` whose worker never checks for updates.
*   **`web/assets/assets/pdfs/simone_pio_caronia_cv.pdf`**: a copy of the CV at
    the old URL (G5). The new link points to `web/cv/simone_pio_caronia_cv.pdf`.
*   **`web/404.html`**: English, with a link to `/` and to `/it/`. GitHub Pages
    serves it for any unknown path.

### Deploy and versioning

One workflow, `.github/workflows/build_and_deploy.yml`, replaces the current
file. It runs on push to `main` and on manual dispatch.

```text
 build ──► deploy (environment: github-pages)
   │
   └──► release (only if tag v<version> does not exist yet)
```

*   **build**: checkout, set up Dart, `dart pub get`, run the tests (including
    the en/it parity test), `dart run jaspr_cli build` (or the `jaspr build`
    command), then `actions/upload-pages-artifact` with `build/jaspr`.
*   **deploy**: `actions/deploy-pages`, with `permissions: pages: write,
    id-token: write`. GitHub replaces the whole site with the uploaded
    artifact, so no stale files remain.
*   **release**: reads `version` from `pubspec.yaml`, checks with
    `git ls-remote --tags` whether `v<version>` exists, and if not creates the
    tag and a GitHub release. A missing version bump skips this job; it never
    blocks deploy.

### Cutover

The cutover is the merge of `feat/to-jaspr-website` into `main`, done in one
sitting:

1.  Record the Lighthouse baseline of the live Flutter site (G3).
2.  Inspect the live `spioc999.github.io` repo (Q3).
3.  Preserve the Flutter source in the old repo: push the current Flutter
    code from `main` (before the merge) to a new branch `flutter-source` of
    `spioc999.github.io`, with its history. It goes on a separate branch, not
    on the Pages branch `main`, so the built Flutter site that branch serves
    stays untouched for rollback. Also tag the same commit `flutter-final` in
    this repo.
4.  Rename the old repo to `spioc999.github.io-flutter` and archive it. The
    site is now down.
5.  Rename this repo to `spioc999.github.io`; in Settings → Pages set the
    source to "GitHub Actions".
6.  Merge the branch into `main`; the workflow builds and deploys.
7.  Check the acceptance list (CUJs 1–5, G6 in a browser that has the Flutter
    worker).
8.  Delete the `GH_PERSONAL_ACCESS_TOKEN` secret and revoke the PAT.

**Rollback** (if step 6 or 7 fails): rename this repo back to `portfolio`,
un-archive the old repo and rename it back to `spioc999.github.io`. Its Pages
settings are unchanged, so the Flutter site returns on its next Pages build.
Downtime is the time between steps 4 and 6 (or the rollback).

## Alternatives Considered

Every rejection below was made by the author during brainstorming or drafting.

### Alternative A: One page with a client-side language toggle

*   **Pros**: one HTML file; no duplicated page metadata.
*   **Cons**: search engines index only the language in the HTML.
*   **Reason for Rejection**: Rejected by author: the Italian content would
    never be indexed, which defeats the SEO goal (G2).

### Alternative B: A separate page per section (`/about`, `/experience`, …)

*   **Pros**: each section could rank on its own; old URLs keep working.
*   **Cons**: more pages × two languages to keep in sync; more navigation.
*   **Reason for Rejection**: Rejected by author: a single page with anchors is
    enough for a personal portfolio.

### Alternative C: Move to a custom domain

*   **Pros**: a personal URL; Pages can be served from any repo name.
*   **Cons**: search ranking resets for a while after a domain change; a domain
    to buy and renew.
*   **Reason for Rejection**: Rejected by author: keep `spioc999.github.io` and
    avoid stacking a domain change on top of a rewrite.

### Alternative D: Keep the two-repo deploy, but wipe the target before copying

*   **Pros**: smallest workflow change; no repo renames; no downtime window.
*   **Cons**: keeps the PAT and the second repo; deploy history lives in a repo
    of build output.
*   **Reason for Rejection**: Rejected by author: one repo, no PAT, and a deploy
    that replaces the whole site are preferred, accepting a short downtime at
    cutover.

### Alternative E: Ship Jaspr through the existing push first, move to `deploy-pages` later

*   **Pros**: one risky change at a time; the framework switch and the deploy
    switch can be rolled back separately.
*   **Cons**: two cutovers; the PAT stays for longer.
*   **Reason for Rejection**: Rejected by author: falls under Alternative D's
    objection; the rename and the new deploy happen together, with a written
    rollback (see Cutover).

### Alternative F: Redesign during the port

*   **Pros**: one project instead of two.
*   **Cons**: a speed or SEO change can no longer be attributed to the
    framework or the design; "sharper" has no finish line.
*   **Reason for Rejection**: Rejected by author: port 1:1 first, redesign as a
    later iteration.

### Alternative G: Fix the age at build time with a scheduled rebuild on 20 October, or remove the age

*   **Pros**: no browser code at all.
*   **Cons**: GitHub turns off scheduled workflows after 60 days without repo
    activity, so the rebuild can silently stop; removing the age changes the
    content.
*   **Reason for Rejection**: Rejected by author: the `Birthday` component
    computes the age in the browser, and it doubles as the Jaspr learning piece.

### Alternative H: Strings as ARB files with a build-time loader, or as a Dart const class per language

*   **Pros**: ARB keeps the current files; a Dart class gives compile errors for
    missing keys.
*   **Cons**: ARB needs a custom parser; both leave prose as strings in code
    instead of markdown.
*   **Reason for Rejection**: Rejected by author: use `jaspr_content` (markdown
    pages plus YAML data). Neither option changes SEO, since the rendered HTML
    is the same; the missing compile-time check is covered by the en/it parity
    test.

### Alternative I: Whole page in markdown, or markdown files with frontmatter only

*   **Pros**: whole-page markdown uses the most of `jaspr_content`;
    frontmatter-only puts all structure in typed Dart.
*   **Cons**: whole-page markdown repeats untyped structure in both
    `index.md` files; frontmatter-only leaves markdown with nothing to do.
*   **Reason for Rejection**: Rejected by author: prose in markdown, lists from
    YAML through Dart components.

### Alternative J: Build the Jaspr site in a `site/` subfolder and move it at cutover

*   **Pros**: both sites build from one checkout; fixes on `main` merge without
    conflicts.
*   **Cons**: a large move commit at cutover, and every path changes then.
*   **Reason for Rejection**: Rejected by author: the work already lives on its
    own branch, so the branch replaces the Flutter tree in place and the merge
    is the cutover.

### Alternative K: Theme toggle as a Jaspr `@client` component

*   **Pros**: more Jaspr practice.
*   **Cons**: the component starts after the first paint, so the wrong theme
    flashes; a head script is needed anyway.
*   **Reason for Rejection**: Rejected by author: an inline head script plus a
    small plain-JS toggle.

### Alternative L: Confetti drawn on a canvas in Dart, or with a vendored JS library

*   **Pros**: a Dart canvas is all Dart; a library such as `canvas-confetti`
    looks closest to today's burst.
*   **Cons**: the canvas means custom particle code and depends on unverified
    deferred-loading support in Jaspr components; the library adds a
    third-party file and JS interop.
*   **Reason for Rejection**: Rejected by author: CSS-only confetti, accepting a
    simpler look than today's.

### Alternative M: Redirect old section URLs (stub pages or a JS redirect in `404.html`)

*   **Pros**: old `/about`, `/experience`, `/education` links keep working.
*   **Cons**: extra legacy files to carry; those deep links probably only
    worked through a `404.html` fallback anyway.
*   **Reason for Rejection**: Rejected by author: those URLs show the 404 page.

### Alternative N: Drop the version tags and GitHub releases

*   **Pros**: simpler workflow; every push deploys.
*   **Cons**: no named versions to look back at.
*   **Reason for Rejection**: Rejected by author: keep tags and releases, in a
    job separate from deploy.

--------------------------------------------------------------------------------

## Detailed Implementation Plan

All work happens on `feat/to-jaspr-website`. The Flutter tree is deleted on
this branch and the Jaspr project takes the repo root. `main` keeps serving the
Flutter site until the cutover merge. Steps are in the order they should be
done; step 0 settles the open Jaspr questions before anything depends on them.

### Step 0: Spike (answers Q1, Q2, Q5)

In the scratch area (not committed), create a minimal Jaspr static project with
`jaspr_content` 0.5.x containing `content/index.md`, `content/it/index.md`, one
`@client` component that takes a `String` parameter, a `web/404.html` and a
`web/flutter_service_worker.js`. Run `jaspr build` and confirm:

*   `build/jaspr/index.html` and `build/jaspr/it/index.html` exist (Q1). If
    `it/index.html` is missing, switch to two routes rendering the same layout
    and update this plan before continuing.
*   `404.html` and the `flutter_*.js` files are copied unchanged (Q5).
*   The client component receives its parameter in the browser (Q5).
*   The total size of the client JS, gzipped (Q2). Record the number in this
    document. If the projected mobile Performance score falls under the G3
    target, stop and ask the author to choose between G3 and G9.

### Target Files to Delete

#### 1. `lib/**` (86 files) (Delete)

*   **Type / Scope**: the whole Flutter app: `lib/main.dart`, `lib/app/`,
    `lib/constants/`, `lib/core/` (config, locator, resources, routing,
    providers), `lib/interactors/`, `lib/l10n/` (`app_en.arb`, `app_it.arb`),
    `lib/models/`, `lib/modules/`, `lib/ui/`, `lib/utils/`, `lib/views/`.
*   **Proposed Changes**: delete. The text in the ARB files and the data in
    `lib/models/me.dart` are moved to `content/` first (see Files to Create);
    nothing else is ported (Non-Goal: Flutter architecture).

#### 2. `l10n.yaml`, `.metadata` (Delete)

*   **Type / Scope**: Flutter localization and tool metadata.
*   **Proposed Changes**: delete; Jaspr does not use them.

#### 3. `.vscode/launch.json`, `.vscode/mvvm.code-snippets` (Delete)

*   **Type / Scope**: editor config for the Flutter app (both are already in
    `.gitignore` but tracked).
*   **Proposed Changes**: delete; they reference the Flutter entrypoint and the
    MVVM snippets.

#### 4. `web/index.html`, `web/flutter_bootstrap.js` (Delete, then replaced)

*   **Type / Scope**: Flutter host page and loader.
*   **Proposed Changes**: delete `web/index.html`; Jaspr renders the HTML.
    Move its meta tags (description, apple-mobile-web-app, icon links) into
    `PortfolioLayout.buildHead`. `web/flutter_bootstrap.js` is replaced by the
    legacy stub (see Files to Create, 13).

#### 5. `assets/`, `fonts/` (Delete after moving)

*   **Type / Scope**: 21 JPGs, the CV PDF, 4 TTF fonts.
*   **Proposed Changes**: converted copies move into `web/` (see Files to
    Create, 11 and 12); the originals are deleted.

### Target Files to Modify

#### 6. `pubspec.yaml` (Modify: rewrite)

*   **Type / Scope**: package manifest.
*   **Proposed Changes**: `name: spioc_portfolio`, `version: 2.0.0`, Dart SDK
    constraint as required by the Jaspr version chosen. Dependencies: `jaspr`,
    `jaspr_content` (^0.5.4), `markdown`, `yaml` (for the parity test).
    Dev dependencies: `jaspr_builder`, `build_runner`, `test`, `lints`. Add
    `jaspr: mode: static`. Remove the `flutter:` section and the derry
    `scripts:` section. Versions are pinned to what `jaspr create` produces on
    the day of implementation.

#### 7. `analysis_options.yaml` (Modify)

*   **Type / Scope**: lints.
*   **Proposed Changes**: replace `package:flutter_lints/flutter.yaml` with
    `package:lints/recommended.yaml`.

#### 8. `.gitignore` (Modify)

*   **Type / Scope**: ignore rules.
*   **Proposed Changes**: add `.dart_tool/`, `build/`, and the generated
    `lib/*.options.dart` files if `jaspr create` does not commit them; remove
    the Flutter-only entries (`migrate_working_dir/`, Flutter `.packages`
    rules).

#### 9. `.github/workflows/build_and_deploy.yml` (Modify: rewrite)

*   **Type / Scope**: CI/CD.
*   **Proposed Changes**: as described in "Deploy and versioning":
    *   Triggers: `push` to `main`, `workflow_dispatch`.
    *   `permissions: contents: write, pages: write, id-token: write`.
    *   `concurrency: group: pages, cancel-in-progress: false`.
    *   Job `build`: `actions/checkout@v4`, `dart-lang/setup-dart@v1`
        (stable), `dart pub get`, `dart test`, `dart pub global activate
        jaspr_cli`, `jaspr build`, `actions/upload-pages-artifact@v3` with
        `path: build/jaspr`.
    *   Job `deploy` (needs `build`): `environment: github-pages`,
        `actions/deploy-pages@v4`.
    *   Job `release` (needs `deploy`): read `version` from `pubspec.yaml`
        with `grep`/`sed`; if `git ls-remote --tags origin "v$VERSION"` is
        empty, create and push tag `v$VERSION` and run `gh release create
        "v$VERSION" --generate-notes`; otherwise print "tag exists, skipping"
        and exit 0.
    *   Remove the PAT clone, `cp -r -f`, derry, and `GH_USERNAME`/`GH_EMAIL`.

#### 10. `README.md` (Modify: rewrite)

*   **Type / Scope**: project documentation.
*   **Proposed Changes**: replace the Flutter badges, MVVM section and project
    structure with: what the site is, how to run it (`jaspr serve`), how to
    build (`jaspr build`), where content lives (`content/` rules: prose in
    markdown, lists in YAML, en/it keys must match), how deploy and releases
    work, and the date after which the legacy files can be removed.

### Target Files to Create

#### 11. `web/images/*.webp` (Create, 21 files)

*   **Type / Scope**: images converted from `assets/imgs/*.jpg`.
*   **Proposed Changes**: same names with `.webp`, converted with
    `cwebp -q 80`. Each `<img>` gets `width`, `height`, and `loading="lazy"`
    except the hero photos.

#### 12. `web/fonts/*.woff2` (Create, 4 files)

*   **Type / Scope**: `BebasNeue-Regular`, `FiraSansCondensed-Regular`,
    `-SemiBold`, `-Bold`.
*   **Proposed Changes**: converted from the TTFs with `fonttools` (`pyftsubset`
    with the Latin and Latin-1 Supplement ranges, so Italian accents work,
    `--flavor=woff2`). Declared with `@font-face` and `font-display: swap` in
    `web/styles.css`; only Bebas Neue is preloaded.

#### 13. Legacy files in `web/` (Create)

*   `web/flutter_service_worker.js`: the kill switch, as specified in "Legacy
    files". Loop guard: navigate to the same URL with `?sw-cleared=1` only if
    the current URL does not already carry it.
*   `web/flutter_bootstrap.js` and `web/main.dart.js`: stubs that call
    `navigator.serviceWorker.getRegistrations()`, unregister each, then
    `location.reload()` once (same loop guard).
*   `web/assets/assets/pdfs/simone_pio_caronia_cv.pdf`: CV at the old URL (G5).
*   `web/404.html`: standalone page (inline CSS, same fonts and colours), text
    from the old `notfound_*` ARB strings, links to `/` and `/it/`.
*   Each file starts with a comment: "Legacy from the Flutter site; remove after
    <cutover date + 12 months>".

#### 14. `web/cv/simone_pio_caronia_cv.pdf` (Create)

*   **Type / Scope**: the CV at its new URL, linked by `<CvLink/>`.

#### 15. `web/favicon.png`, `web/icons/*.png`, `web/manifest.json` (Keep, Modify)

*   **Type / Scope**: existing icons and manifest.
*   **Proposed Changes**: keep the icon files as they are. In
    `manifest.json`, set `start_url` to `/`, keep root-absolute `/icons/...`
    paths so they work from `/it/`, and remove Flutter-specific fields.

#### 16. `web/icons/svg/*.svg` (Create)

*   **Type / Scope**: icons that replace `simple_icons` and Material icons.
*   **Proposed Changes**: brand icons (cisco, dart, databricks, docker,
    firebase, flutter, git, github, githubactions, instagram, kotlin, linkedin,
    nodedotjs, oracle, python, swift) from the Simple Icons project (CC0),
    taken from the release matching the `simple_icons` package version in use
    today, so no icon is missing. UI icons (business, dark mode, light mode,
    download, language, map, school) from Material Symbols (Apache 2.0).
    Rendered inline at build time so they follow the theme colour.

#### 17. `web/styles.css` (Create)

*   **Type / Scope**: all styles.
*   **Proposed Changes**: CSS variables for the two themes under
    `[data-theme="dark"]` and `[data-theme="light"]` (colours taken from
    `lib/app/portfolio_app_theming.dart`); layout with flexbox and media
    queries at the breakpoints in `lib/core/config/responsive_config.dart`;
    keyframes for the photo rotation and avatar ring; a
    `prefers-reduced-motion` block that stops both. No confetti styles: those
    are injected by the `Birthday` component (file 24).

#### 18. `web/theme.js` (Create)

*   **Type / Scope**: theme toggle, loaded with `defer`.
*   **Proposed Changes**: on click of `#theme-toggle`, flip `data-theme` on
    `<html>`, save `theme` (`"dark"` or `"light"`) to localStorage, update the
    button's `aria-label` and icon.

#### 19. `lib/main.server.dart` (Create)

*   **Type / Scope**: server entrypoint (runs at build time).
*   **Proposed Changes**: `Jaspr.initializeApp(options:
    defaultServerOptions)`, then `runApp(ContentApp.custom(...))` with
    `FilesystemLoader('content')`, `FilesystemDataLoader('content/_data')`,
    `MustacheTemplateEngine()`, `MarkdownParser()`, the custom components from
    files 23–25, and `layouts: [PortfolioLayout()]`.

#### 20. `lib/main.client.dart` (Create)

*   **Type / Scope**: client entrypoint.
*   **Proposed Changes**: `Jaspr.initializeApp(options:
    defaultClientOptions)`, `runApp(const ClientApp())`. Only `Birthday` is
    `@client`, so only it is hydrated.

#### 21. `lib/layout/portfolio_layout.dart` (Create)

*   **Type / Scope**: `PortfolioLayout extends PageLayoutBase`,
    `name => 'portfolio'`.
*   **Proposed Changes**:
    *   `buildHead(page)`: `yield* super.buildHead(page)`; then canonical
        (`https://spioc999.github.io` + `page.url`), three `hreflang` links,
        `og:locale`, `og:url`, the icon and manifest links, a `preload` for
        Bebas Neue, `styles.css`, `theme.js` (defer), and the inline theme
        script (body below).
    *   Inline theme script, in order: read `localStorage.theme`; if absent,
        read `localStorage['flutter.themeMode']` and JSON-parse it (Flutter's
        `shared_preferences` stores the `ThemeMode.name` as a JSON string:
        `"dark"`, `"light"` or `"system"`; see `lib/modules/shared_pref.dart`
        and `web/flutter_bootstrap.js:12-15`); use it if it is `"dark"` or
        `"light"`; otherwise use `prefers-color-scheme`. Set
        `document.documentElement.dataset.theme`. Wrap in `try/catch` so a
        corrupt value falls through to `prefers-color-scheme`.
    *   `buildBody(page, child)`: `<html lang>` from `page.data.page['lang']`;
        nav (anchor links, theme button, `<a href=alternate hreflang=...>` to
        the other language), hero (name, role, two stacked photos for the CSS
        rotation, avatar with ring), `main` with `child`, footer ("Created with
        Jaspr & 💚 by me" / Italian equivalent from the locale YAML).

#### 22. `lib/content/data.dart` (Create)

*   **Type / Scope**: small helpers shared by the list components.
*   **Proposed Changes**: `Map profile(BuildContext)`,
    `Map strings(BuildContext)` (reads `page.data[lang]`), and
    `String formatPeriod(DateTime start, DateTime? end, String lang)` porting
    the rule from `portfolio_time_bounded_layout.dart:56-74` (month shown only
    when start and end are in the same year; open end → "present"/"presente").
    `String markdownToHtml(String)` wraps the `markdown` package.

#### 23. `lib/components/sections/*.dart` (Create, 9 files)

*   **Type / Scope**: server-only components registered as
    `CustomComponent(pattern: '<Name>', ...)`: `experiences.dart`,
    `education.dart`, `tech_stack.dart`, `soft_skills.dart`, `hobbies.dart`,
    `projects.dart`, `certifications.dart`, `contacts.dart`, `cv_link.dart`.
*   **Proposed Changes**: each reads its list from `profile.yaml`, joins the
    text by `id` from the locale YAML, and renders semantic HTML (`<section>`,
    `<article>`, `<h3>`, `<time datetime>`, `<a rel="noopener">`). Experience
    and education are newest first, as today. `CvLink` opens
    `/cv/simone_pio_caronia_cv.pdf` in a new tab.

#### 24. `lib/components/birthday.dart` (Create)

*   **Type / Scope**: the only `@client` component.
*   **Proposed Changes**: `@client class Birthday extends StatefulComponent`
    with `final String dob` (ISO date). Pure function
    `({int age, bool isBirthday}) birthdayInfo(DateTime dob, DateTime now)`
    (age = full years, correct across the day before and on the birthday, and
    for 29 February). Server render: age from build-time `DateTime.now()`, no
    birthday line. Browser: recompute with local `DateTime.now()`; if
    `isBirthday`, render the line as a `<button>` and insert a `<style>`
    element with the confetti keyframes and `.confetti` rules (kept as a string
    constant in this file), so nothing confetti-related reaches the page on
    other days; on click (skipped if
    `matchMedia('(prefers-reduced-motion: reduce)')` matches) append 50
    `<span class="confetti">` with random `left`, `--hue`, `animation-delay`
    (0–0.6 s) and `animation-duration` (2–3.5 s) to a fixed container, and
    remove each on `animationend`. The age text comes from the locale YAML as
    a template with `{age}`, passed in as a parameter. If step 0 shows that
    `@client` parameters do not reach the browser, the server instead writes
    `data-dob` on the component's root element and the component reads it from
    the DOM.

#### 25. `lib/components/birthday_tag.dart` (Create)

*   **Type / Scope**: the server-side `CustomComponent` for `<Birthday/>`.
*   **Proposed Changes**: reads the date of birth from `profile.yaml` and the
    age template from the locale YAML, and renders `Birthday(dob: ...,
    template: ..., birthdayLine: ...)`. Kept separate because `Birthday` cannot
    call `context.page`.

#### 26. `content/index.md`, `content/it/index.md` (Create)

*   **Type / Scope**: the two pages.
*   **Proposed Changes**: frontmatter `title` ("Simone Pio Caronia | Software
    Engineer" / Italian), `description`, `image` (`/images/me_smiling.webp`),
    `lang`, `alternate`, `layout: portfolio`. Body: section headings with
    `{#about}`, `{#experience}`, `{#education}` anchors (or raw `<h2 id>` if the
    parser does not support attribute syntax); intro prose with
    `<Birthday/>`; the custom tags in the order the Flutter views show them.
    Prose is moved from `app_en.arb` / `app_it.arb` (keys `aboutme_*`,
    `home_*`). The project blurb for this repo changes from "developed in
    Flutter with Provider and MVVM" to "built with Jaspr and jaspr_content".

#### 27. `content/_data/profile.yaml`, `content/_data/en.yaml`, `content/_data/it.yaml` (Create)

*   **Type / Scope**: the data moved from `lib/models/me.dart` and the ARB
    files.
*   **Proposed Changes**: `profile.yaml`: `firstName`, `lastName`,
    `initials`, `dateOfBirth` (ISO), `photos`, `cv`, `contacts` (`id`, `url`,
    `icon`), and lists `experiences`, `otherExperiences`, `educations`,
    `technologies`, `softSkills`, `hobbies`, `projects`, `certifications`,
    each entry with `id` and non-text fields (dates ISO, URLs, image and icon
    paths, `workingType` as an enum string). `en.yaml` / `it.yaml`: `ui`
    (section titles, nav, theme labels, language link, footer, 404, birthday
    line, age template), `workingType` labels, and per-`id` text maps for
    every list. Every ARB key that is still used is moved; unused ones are
    dropped.

#### 28. `test/content_parity_test.dart` (Create)

*   **Type / Scope**: unit test (`package:test`, `package:yaml`).
*   **Proposed Changes**: load `en.yaml` and `it.yaml`, flatten to dotted key
    paths, expect the two key sets to be equal (print the difference on
    failure). Also expect every `id` in `profile.yaml` lists to have an entry
    in both locale files.

#### 29. `test/birthday_info_test.dart` (Create)

*   **Type / Scope**: unit test for `birthdayInfo`.
*   **Proposed Changes**: cases: day before the birthday, on the birthday, day
    after, 31 December, a 29 February date of birth in a non-leap year.

#### 30. `test/format_period_test.dart` (Create)

*   **Type / Scope**: unit test for `formatPeriod`.
*   **Proposed Changes**: same-year range shows months; cross-year range shows
    years; open end shows "present" / "presente".

#### 31. `docs/lighthouse/baseline/*.json`, `docs/lighthouse/after/*.json` (Create)

*   **Type / Scope**: measurement records for G3.
*   **Proposed Changes**: run `npx lighthouse@12 https://spioc999.github.io/
    --preset=desktop` and the default mobile preset, 3 runs each, output JSON.
    `docs/lighthouse/README.md` records the Lighthouse version, date, the
    medians, and the G3 targets met or missed.

#### 32. `docs/cutover.md` (Create)

*   **Type / Scope**: runbook.
*   **Proposed Changes**: the 8 cutover steps and the rollback from the
    Technical Plan, as a checklist with the exact `gh repo rename`, `gh repo
    archive`/`unarchive`, and `git push <old-repo> main:flutter-source`
    commands, plus the acceptance checks.

### Verification Plan

*   **Compilation/Build**: `jaspr build` succeeds; `build/jaspr/` contains
    `index.html`, `it/index.html`, `404.html`, `flutter_service_worker.js`,
    `flutter_bootstrap.js`, `main.dart.js`,
    `assets/assets/pdfs/simone_pio_caronia_cv.pdf`, `cv/...pdf`.
*   **Unit Tests**: `dart test` (parity, birthday, period).
*   **Static Analysis & Linting**: `dart analyze` with no issues.
*   **HTML checks (manual, before merge)**: with JavaScript disabled, both
    pages show all text (G1); view source shows `lang`, title, description,
    canonical, three `hreflang` links (G2); the W3C validator reports no
    errors on both pages.
*   **Behaviour checks (manual, `jaspr serve`)**: theme survives reload with
    no flash, and a localStorage `flutter.themeMode` set by hand is honoured;
    with the system clock set to 20 October the birthday line and confetti
    appear, and on 19 October they do not; with reduced motion on, nothing
    animates.
*   **Cutover checks**: CUJs 1–5. For G6: in a browser profile that visited
    the Flutter site before cutover, open the site, confirm the Jaspr page
    appears after at most one reload, and confirm
    `navigator.serviceWorker.getRegistrations()` returns an empty list.
*   **Success metric**: `docs/lighthouse/after` medians meet the G3 targets.

--------------------------------------------------------------------------------

*Drafted with EGM*
