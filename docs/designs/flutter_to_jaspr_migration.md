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
*   **G3. Measured improvement.** One Lighthouse run (Lighthouse 12, mobile
    and desktop) on the live Flutter site gives the baseline. The same run on
    the `jaspr build` output served locally is the go/no-go check before the
    cutover merge, and must meet all of these:
    *   SEO: at least 95 on both mobile and desktop (revisit after the baseline;
        Q3 suggests the baseline is low).
    *   Performance: at least 90 on mobile and at least 95 on desktop, and
        never lower than the baseline.
    *   Accessibility: never lower than the baseline.

    Scores go in `docs/lighthouse.md`; one more run on the live site after
    cutover confirms them.
*   **G4. Feature parity with today's site.**
    *   English and Italian, switchable with a link between `/` and `/it/`.
        The link goes to the top of the other page; the current `#anchor` is
        not kept.
    *   Light/dark theme toggle, with the visitor's saved choice kept and no
        wrong-theme flash on load. One intended change: a visitor with no saved
        choice gets their operating system's theme instead of dark (see
        Non-Goals).
    *   The age in the bio is right on every day of the year, and the birthday
        line and tap-to-play confetti appear only on the birthday (20 October),
        in the visitor's local time.
    *   The CV opens from a link (see G5 for the old URL).
    *   The rotating hero photo with its spinning gradient ring, and the same
        ring on the hobby images.
    *   A 404 page.
*   **G5. The old CV link keeps working.** The old
    `/assets/assets/pdfs/simone_pio_caronia_cv.pdf` URL still opens the PDF.
*   **G6. Returning visitors get the new site.** A browser that visited the
    Flutter site shows the Jaspr site once its HTTP cache of `index.html`
    expires (GitHub Pages sets 10 minutes). No service worker cleanup is
    needed: no deploy of the Flutter site ever registered one (see Q3).
*   **G7. A deploy that replaces the whole site.** Every deploy publishes the
    complete build output, needs no PAT, and can be re-run without a version
    bump. Tagging and GitHub releases run in a separate job that only fires on a
    new version.
*   **G8. A cutover with a known rollback.** The repo rename and first deploy
    happen in one sitting, following a written runbook that includes the steps
    to undo it.
*   **G9. Learn Jaspr in a real component.** The birthday behaviour is a Jaspr
    `@client` component. It is the only Jaspr browser code on the site. There
    is no byte budget: the Phase 0 spike measured 57.7 KB gzipped for it, with
    Lighthouse mobile Performance 100 and Total Blocking Time 0 ms (Q2). The
    component stays as long as the go/no-go Lighthouse run on the real page
    meets G3. If that run misses G3 and the script is the cause (check the
    Lighthouse "Reduce unused JavaScript" and TBT audits), the behaviour is
    rewritten as `web/birthday.js` (file 21b) and G9 moves to a later
    iteration. G3 wins over G9.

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
    derry scripts (a Dart script runner configured in `pubspec.yaml`) are
    deleted, not rewritten.
*   **Redirects for old section URLs.** `/about`, `/experience` and
    `/education` are not redirected and show the 404 page. Decided by the
    author: the live repo has no `404.html` (Q3), so these URLs already return
    404 today, and Google indexes the site mostly as one URL.
*   **Dark as the default theme for new visitors.** Today a visitor with no
    saved choice gets dark (`lib/core/providers.dart:66`). The new site follows
    `prefers-color-scheme` instead. Decided by the author; saved choices are
    still honoured.
*   **Analytics.** Lighthouse is the only success measure.
*   **Jaspr browser code for anything other than the birthday component.** The
    theme toggle, photo rotation and avatar ring use plain JS or CSS.

## Open Questions

*   **Q1 (answered, Phase 0, 2026-12-13). Does `jaspr_content` serve
    `content/it/index.md` at `/it/`?** Yes: the build writes `it/index.html`.
    `context.page.url` is `/it` without a trailing slash, so canonical and
    `hreflang` URLs must be built as `https://spioc999.github.io` + url + `/`
    (except for `/`).
*   **Q2 (measured, Phase 0). How big is the birthday component's
    JavaScript?** 176 KB raw, 57.7 KB gzipped at the default `-O2` (54.5 KB at
    `-O4`), for a component with a few `universal_web` calls. The script is
    `defer`red and loaded on every page. Lighthouse mobile on the spike page
    (served locally) scored Performance 100, Total Blocking Time 0 ms, bootup
    0.0 s. Decided by the author: no byte budget; G9 is judged by the go/no-go
    Lighthouse run on the real page.
*   **Q3 (answered 2026-12-13). What does the live `spioc999.github.io` repo
    contain?** No `CNAME` and no `404.html` (so the old section URLs already
    404). Stale files from the `cp -f` deploy: `main.dart.wasm` (2.7 MB) and
    `main.dart.mjs`. The old CV is at `assets/assets/pdfs/`. All 10 deploys
    (2024-10-26 to v1.5.1) call `_flutter.loader.load` without
    `serviceWorkerSettings`, so `flutter_service_worker.js` was never
    registered; the site was not hosted elsewhere before. Current title is
    "Simone Pio Caronia" and the meta description is "Portfolio website 🧑🏽‍💻.",
    so the SEO baseline will be low; revisit the G3 SEO target after the
    baseline run.
*   **Q4 (answered). How is the new workflow tested before the rename?** The
    `build` job also runs on pull requests to `main`, so it is exercised on
    every push to the branch's PR. The `deploy` job runs only on `main`, so it
    is first exercised at cutover step 6. No base-path setting is added.
*   **Q5 (answered, Phase 0). Jaspr details.** Verified in a spike build on
    Dart 3.14.0:
    *   Files in `web/` are copied unchanged, including `404.html` and the
        nested `assets/assets/pdfs/` path.
    *   `_data/<name>.yaml` is `context.page.data['<name>']`.
    *   `lang` in frontmatter sets `<html lang>` automatically (do not set it
        in the layout). `<base href="/">` is emitted by default, so
        root-absolute paths work on `/it/`.
    *   Custom tags are replaced inside the markdown body, raw
        `<h2 id="about">` is kept, and `context.page.url` is `/` and `/it`.
    *   `@client` parameters are serialized into the page (an HTML comment) and
        the server renders the full component, so the age is in the HTML.
    *   Build command `jaspr build`, output `build/jaspr/`.
    *   `hreflang` links must be absolute URLs (Lighthouse flagged a relative
        one).
    *   **Toolchain (decided by the author: stable Jaspr).** Stable Jaspr
        (`jaspr` and `jaspr_builder` 0.23.5, `jaspr_content` 0.5.4,
        `jaspr_cli` 0.23.5) does not resolve on Dart 3.14.0 (`jaspr_builder`
        needs `analyzer` 12, `build_web_compilers` needs 13). It resolves and
        builds on **Dart 3.13.7**, with the same spike code (client JS 47.2 KB
        gzipped). So the project pins Dart 3.13.7: locally with `mise`
        (`mise.toml`, run `mise install`), in CI through
        `dart-lang/setup-dart` with `sdk: 3.13.7`. Both places change together
        when the pin is lifted. The 0.24 beta line also works on 3.14 and is the
        upgrade path once it is stable.
    *   **Browser APIs:** a `@client` file is also compiled for the server, so
        it must import `package:universal_web/web.dart` and
        `package:universal_web/js_interop.dart` (never `package:web` or
        `dart:js_interop`) and guard browser calls with `kIsWeb`.
    *   `ContentApp` injects about 20 KB of default theme CSS inline into every
        page; the page HTML is 23 KB (3.4 KB gzipped). Phase 2 must check that
        it can be switched off (file 8).

## Critical User Journeys (CUJs)

### CUJ 1: A recruiter finds the site from a search

*   **Given**: the site is deployed and indexed.
*   **When**: someone searches for "Simone Pio Caronia" in English or in
    Italian.
*   **Then**: the result shows a translated title and description in the
    searcher's language, and clicking it opens `/` or `/it/` with the content
    visible before any JavaScript runs.

### CUJ 2: A returning visitor who had the Flutter site cached

*   **Given**: a browser that visited the Flutter site and saved the dark or
    light theme.
*   **When**: the visitor opens `https://spioc999.github.io/` more than 10
    minutes after cutover.
*   **Then**: the Jaspr site shows, in the theme they had saved.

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
    and neither the birthday line nor the confetti styles are added to the
    page. (The component's code itself loads every day.)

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
writes the result plus the files from `web/` into `build/jaspr/` (unverified;
Phase 0 checks it). That folder is the whole website. GitHub Pages serves it as
plain files; nothing runs on a server.

```text
 content/index.md ──┐        content/_data/{profile,en,it}.yaml
 content/it/index.md┤              │
                    ▼              ▼
              ContentApp (build machine, Dart)
         MarkdownParser + PortfolioLayout + custom tags
                    │
      ┌─────────────┼───────────────────────┐
      ▼             ▼                       ▼
  /index.html   /it/index.html     Birthday component JS
      │             │                       │
      └──── web/ (fonts, images, CV, icons, styles.css, theme.js, 404.html) ──┘
                    │
                    ▼
            build/jaspr/  ──►  actions/upload-pages-artifact  ──►  GitHub Pages
```

### Content: where each kind of text lives

The rule: **free prose is markdown; anything with data in it or repeated in a
list is YAML, rendered by a Dart component.** No template engine is used: the
markdown body contains only prose, raw `<h2 id>` headings and custom tags.

**Page skeleton** (`content/index.md`; `content/it/index.md` has the same
structure with Italian text):

```markdown
---
title: "Simone Pio Caronia | Mobile & AI Engineer"
description: "<one-sentence summary, en>"
image: /images/me_smiling.webp
lang: en
alternate: /it/
layout: portfolio
---

<h2 id="about">About me</h2>

<Intro/>
<CvLink/>
<TechStack/>
<SoftSkills/>
<Hobbies/>
<Projects/>
<Certifications/>

<h2 id="experience">Experience</h2>

<Experiences/>

<h2 id="education">Education</h2>

<Education/>
```

The hero (name, role, photo, contacts), navigation and footer are not in the
markdown; `PortfolioLayout` renders them. After the port, the markdown files
hold section titles and the page metadata; they become the place for new prose
sections later.

**`content/_data/profile.yaml`** holds every non-translated value from
`lib/models/me.dart`:

```yaml
firstName: Simone Pio
lastName: Caronia
initials: SPC
role: Mobile & AI Engineer
dateOfBirth: 1999-10-20
photos: [/images/me_serious.webp, /images/me_smiling.webp]
cv: /assets/assets/pdfs/simone_pio_caronia_cv.pdf
projectsUrl: https://github.com/spioc999?tab=repositories
contacts:
  - { id: github, url: "https://github.com/spioc999/", icon: github }
technologies:               # no translated text
  - { name: Flutter, icon: flutter }
softSkills:                 # text in locale files
  - { id: problemsolving, emoji: "🧠" }
hobbies:
  - { id: racket, image: /images/hobby_racket.webp }
projects:
  - id: portfolio
    title: Portfolio
    techIcons: [dart]
    hashtags: [jaspr]
    links: [{ id: repo, url: "https://github.com/spioc999/portfolio" }]
certifications:             # no translated text
  - { label: "<as in me.dart>", icon: cisco }
experiences:
  - id: alpiantech
    company: Alpian Tech
    companyUrl: https://www.alpiantech.com/
    logo: /images/experience_alpiantech.webp
    start: 2023-01-01
    end: null               # null = present
    workingType: hybrid
    locality: rome          # key into the locale `places` map
otherExperiences:
  - { id: shopassistant, start: ..., end: ... }
educations:
  - { id: ucbm, instituteUrl: ..., logo: ..., start: ..., end: ..., locality: rome }
```

(Values shown are illustrative; the port copies every entry and field from
`me.dart`.)

**`content/_data/en.yaml` and `it.yaml`** hold every translated string:

```yaml
ui:
  intro: "Hello👋! My name is {firstName}, I am {age} years old and ..."
  birthdayLine: "PS: Today it's my birthday, let's celebrate!🎉"
  downloadCv: Download my CV
  viewMore: View more
  present: Present
  grade: Grade
  otherExperiences: Other experiences
  sections: { intro: Intro, techStack: ..., softSkills: ..., hobbies: ...,
              projects: ..., certifications: ..., about: ..., experience: ...,
              education: ... }
  themeToggle: Switch theme
  languageLink: Italiano
  footer: "Created with Jaspr & 💚 by me"
places: { rome: Rome, dublin: Dublin, sicily: Sicily }
workingType: { remote: ..., hybrid: ..., inPresence: ..., internship: ...,
               summerWorkExperience: ... }
softSkills: { problemsolving: Problem solving, ... }
hobbies: { racket: ..., ... }
projects:
  portfolio: { description: "...", links: { repo: "Repository" } }
experiences:
  alpiantech: { role: ..., description: "<markdown>" }
otherExperiences:
  shopassistant: { role: ..., description: ... }
educations:
  ucbm: { degree: ..., institute: ..., grade: ..., description: ... }
```

Every key in `lib/l10n/app_en.arb` (Flutter's ARB localization file) maps to one of these, except
`generic_error`, `notfoundview_*` (hard-coded in `404.html`) and
`*_tooltip` (become `themeToggle` / `languageLink`). The two locale files must
have the same key paths; `test/content_parity_test.dart` enforces it. Lists
with no translated text (`technologies`, `certifications`, `contacts`) have no
locale entries and are skipped by the test.

### Rendering: the layout and the components

*   **`PortfolioLayout`** (extends `PageLayoutBase`, matched by
    `layout: portfolio`):
    *   `buildHead`: the base head (title, description, Open Graph from
        frontmatter), canonical, `hreflang="en"`, `hreflang="it"`,
        `hreflang="x-default"` (→ `/`), favicon, icon and manifest links, a
        font preload, `styles.css`, `theme.js` (`defer`), and the inline theme
        script. Every `href` starts with `/`, so the same head works on `/it/`.
    *   `buildBody`: sets `<html lang>` from frontmatter `lang`; renders the
        nav (anchor links, theme button, link to `alternate`), the hero
        (name, role, the two photos with the ring, contact icons), the markdown
        body, and the footer.
*   **Section components** (`Intro`, `CvLink`, `TechStack`, `SoftSkills`,
    `Hobbies`, `Projects`, `Certifications`, `Experiences`, `Education`) are
    server-only components registered as `CustomComponent`s. Each reads
    `context.page.data['profile']` and `context.page.data[lang]`, joins by `id`,
    and renders semantic HTML. `Experiences` renders `experiences` and then,
    under the "Other experiences" label, `otherExperiences`. Descriptions are
    markdown, converted at build time with the `markdown` package. `Intro`
    renders the `Birthday` client component.
*   **Period format** (port of `portfolio_time_bounded_layout.dart:56-74`):
    *   start: `MMM` if start and end are in the same year, else `MMM yyyy`;
    *   end: `MMM yyyy`, or `ui.present` if there is no end date;
    *   output: `START - END`, upper-cased.
    *   Month abbreviations come from a fixed table, no `intl` dependency:
        en `Jan … Dec`; it `gen feb mar apr mag giu lug ago set ott nov dic`
        (the forms `intl` `MMM` gives today).
    *   Example: Mar 2021 – Sep 2021 → `MAR - SEP 2021`; Mar 2021 – open →
        `MAR 2021 - PRESENT`.
*   **Styling** is plain CSS in `web/styles.css`:
    *   Breakpoints from `lib/constants/dimens.dart`: tablet ≥ 600 px, desktop
        ≥ 1150 px. Content max width 1080 px. Body padding 24 px (mobile),
        64 px (tablet), `max(100px, (100vw - 1080px) / 2)` (desktop), 48 px
        vertical.
    *   Fonts: Bebas Neue for display and headlines, Fira Sans Condensed for
        body; sizes from `PortfolioAppTheming._textTheme` (display 112/86/68,
        headline 38/30/26, title 25/21/17, body 17/15/13), switched per
        breakpoint as `lib/utils/responsive_values.dart` does.
    *   Colours (measured from the live Flutter site on 2026-12-13; the code
        only has `ColorScheme.fromSeed(Colors.greenAccent)`): dark theme
        background `#141218`, text `#fff`, accent `#90d5ad`, ring `#8ed3ac` →
        `#254e5a`, rule lines `#a1a1a3`, footer line `#313035`; light theme
        background `#fff`, text `#000`, accent `#266a4a`, ring `#266a4a` →
        `#bce7f6`, rule lines `#9f9f9f`. The nav logo is a white square (dark)
        or a black square (light).
    *   Square buttons, 12 px radius on cards, no shadows.

### Browser behaviour (the only code that runs in the visitor's browser)

| Behaviour | Mechanism | JS shipped |
| --- | --- | --- |
| Theme on first paint | Inline `<script>` in `<head>`: (1) `localStorage.theme` if `"dark"`/`"light"`; else (2) `localStorage['flutter.themeMode']` JSON-parsed, if `"dark"`/`"light"`; else (3) `prefers-color-scheme`. A stored `"system"` or a parse error falls through to (3). Sets `data-theme` on `<html>`. | ~300 bytes inline |
| Theme toggle | `web/theme.js` (`defer`): click flips `data-theme`, saves `theme`, updates the button's `aria-label` (text from `ui.themeToggle`, rendered into a `data-` attribute) and icon. The button is rendered with both icons; CSS shows the one matching `data-theme`, so it is right on first paint. | < 1 KB |
| Rotating hero photo and ring | The two photos stacked; CSS keyframes swap them every 2 s; a `conic-gradient` ring rotates behind the photo; `:hover` / `:focus-visible` grows it. Hobby images get the same ring. All stop under `prefers-reduced-motion`. | none |
| Language switch | Plain `<a href="{alternate}">`. | none |
| Intro age, birthday line, confetti | `Birthday` `@client` component. | Jaspr runtime + component (57.7 KB gzipped, Q2) |

**The `Birthday` component.** `Intro` renders `Birthday(dob, introTemplate,
firstName, birthdayLine)`. On the server it fills `{firstName}` and `{age}`
(age as of build day), so the HTML always has the full sentence. In the
browser it recomputes the age from the visitor's local date. Only if the local
date is 20 October does it insert a `<style>` element with the confetti CSS
and render the birthday line as a `<button>`. A click (ignored under
`prefers-reduced-motion`) adds about 50 `<span class="confetti">` with random
colour, horizontal position, delay (0-0.6 s) and duration (2-3.5 s), each
removed on `animationend`. The component never calls `context.page`, which
throws in the browser. If Phase 0 shows the JS is over budget, or that
parameters do not reach the browser, the same behaviour is written in
`web/birthday.js` reading `data-dob` and `data-*` text attributes from the
server-rendered element.

### Old URLs and the 404 page (shipped from `web/`)

No service worker kill switch or Flutter loader stubs are shipped: no Flutter
deploy ever registered a service worker (Q3), so a returning visitor only holds
the old `index.html` in the normal HTTP cache, which expires within 10 minutes.

*   **`web/assets/assets/pdfs/simone_pio_caronia_cv.pdf`**: the only copy of
    the CV. It keeps the old URL working (G5) and `<CvLink/>` links to it, so
    there is no second copy to go stale.
*   **`web/404.html`**: English, with a link to `/` and to `/it/`. GitHub Pages
    serves it for any unknown path.

### Deploy and versioning

One workflow, `.github/workflows/build_and_deploy.yml`, replaces the current
file. Triggers: push to `main`, pull request to `main`, manual dispatch.

```text
 build ──► deploy ──► release
 (always)  (main only) (main only; skips itself if tag v<version> exists)
```

*   **build** (`permissions: contents: read`): checkout, set up Dart,
    `dart pub get`, `dart analyze`, `dart test`, the build command settled in
    Phase 0, then `actions/upload-pages-artifact` with the output folder.
*   **deploy** (`if: github.ref == 'refs/heads/main'`, `environment:
    github-pages`, `permissions: pages: write, id-token: write`):
    `actions/deploy-pages`. GitHub replaces the whole site with the artifact,
    so no stale files remain.
*   **release** (`if: github.ref == 'refs/heads/main'`, `permissions:
    contents: write`, `GH_TOKEN: ${{ github.token }}`): read `version` from
    `pubspec.yaml`; fail if it does not match `^[0-9]+\.[0-9]+\.[0-9]+$`; if
    `git ls-remote --tags origin "v$VERSION"` is empty, create and push the tag
    and run `gh release create "v$VERSION" --generate-notes`; otherwise exit 0.
    It runs after deploy, so a missing version bump never blocks a deploy.

### Cutover

The cutover is the merge of `feat/to-jaspr-website` into `main`, done in one
sitting, once the PR's `build` job is green and the local Lighthouse run meets
G3.

1.  Record the Lighthouse baseline of the live Flutter site if not done yet
    (G3), and confirm the live `spioc999.github.io` repo still matches Q3.
2.  Tag the current `main` of this repo `flutter-final` and push the tag.
3.  Preserve the Flutter source in the old repo (author's request): push this
    repo's `main` with history to a new branch `flutter-source` of
    `spioc999.github.io`. It is not the Pages branch, so the built site stays
    untouched.
4.  Rename the old repo to `spioc999.github.io-flutter`. Do not archive it
    yet. The site is now down.
5.  Rename this repo to `spioc999.github.io`; in Settings → Pages set the
    source to "GitHub Actions".
6.  Merge the PR into `main`; the workflow builds, deploys and releases.
7.  Acceptance checks on `https://spioc999.github.io/`:
    *   G1: with JS disabled, `/` and `/it/` show all text.
    *   G2: view source shows `lang`, title, description, canonical, three
        `hreflang` links on both pages.
    *   G4: theme toggle persists across reload with no flash; language link
        works; CV opens; 404 page shows for `/about`; photo rotates.
    *   G5: the old CV URL opens the PDF.
    *   G7: re-running the workflow without a version bump deploys and skips
        the release.
    *   G3: one Lighthouse run on the live site; record it.
8.  Archive the old repo. Delete the `GH_PERSONAL_ACCESS_TOKEN` secret and
    revoke the PAT.

**Rollback** (if step 6 or 7 fails):

1.  On this repo, reset `main` to `flutter-final` (`git push --force origin
    flutter-final:main`), so no new push runs the Jaspr workflow.
2.  Rename this repo back to `portfolio`.
3.  Rename the old repo back to `spioc999.github.io`.
4.  In the old repo's Settings → Pages, confirm the source is "Deploy from a
    branch: `main`". Trigger a Pages build by pushing an empty commit to its
    `main` (unverified that a rename alone triggers one).

Downtime is the time between steps 4 and 6, or until rollback step 4 finishes.

## Alternatives Considered

Every rejection below was made by the author during brainstorming or drafting.

### Alternative 0: Keep Flutter and only improve its SEO metadata

*   **Pros**: no rewrite; fix the title, description and Open Graph tags in
    `web/index.html` in an hour.
*   **Cons**: the content is still drawn on a canvas, so it is still not in the
    HTML (G1), Italian is still not indexable (G2), and the first load is still
    the Flutter engine (G3).
*   **Reason for Rejection**: Rejected by author: fixes only the metadata part
    of the problem, and does not serve the goal of learning Jaspr.

### Alternative A: One page with a client-side language toggle

*   **Pros**: one HTML file; no duplicated page metadata.
*   **Cons**: search engines index only the language in the HTML.
*   **Reason for Rejection**: Rejected by author: the Italian content would
    never be indexed, which defeats the SEO goal (G2).

### Alternative B: A separate page per section (`/about`, `/experience`, …)

*   **Pros**: each section could rank on its own; old URLs keep working.
*   **Cons**: more pages × two languages to keep in sync; more navigation.
*   **Reason for Rejection**: Rejected by author: a single page with anchors is
    enough for a personal portfolio; separate rankings per section are not
    worth doubling the pages to maintain.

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
    later iteration, so a Lighthouse change can be traced to the framework
    switch.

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
    YAML through Dart components, so list markup is written once in typed Dart
    while prose stays editable as markdown.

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
    small plain-JS toggle, because only a script that runs before first paint
    avoids the flash.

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
*   **Cons**: extra legacy files to carry; the live repo has no `404.html`,
    so those deep links already return 404 today (Q3).
*   **Reason for Rejection**: Rejected by author: those URLs show the 404 page;
    they already 404 today (Q3), so nothing that works now breaks.

### Alternative N: Service worker kill switch and Flutter loader stubs

*   **Pros**: clears a cached Flutter app in browsers that registered
    `flutter_service_worker.js`.
*   **Cons**: three legacy files to keep deployed for months.
*   **Reason for Rejection**: Rejected by author: every Flutter deploy called
    `_flutter.loader.load` without `serviceWorkerSettings`, so no visitor has a
    registered worker (Q3).

### Alternative O: Drop the version tags and GitHub releases

*   **Pros**: simpler workflow; every push deploys.
*   **Cons**: no named versions to look back at.
*   **Reason for Rejection**: Rejected by author: keep tags and releases, in a
    job separate from deploy.

--------------------------------------------------------------------------------

## Detailed Implementation Plan

All work happens on `feat/to-jaspr-website`, with a pull request to `main` open
from the start so the `build` job runs on every push. The work goes in four
phases. The Flutter sources stay in the tree until Phase 3, because Phases 1-2
read from them.

### Phase 0: Spike (answers Q1, Q2, Q5)

In the scratchpad (not committed), create a minimal Jaspr static project with
`jaspr_content` 0.5.x, using the template `jaspr create` offers for content
sites, containing `content/index.md`, `content/it/index.md`, one inline custom
tag, one `@client` component that takes a `String` parameter, one
`_data/sample.yaml`, `web/404.html` and `web/assets/assets/pdfs/test.pdf`.
Build it and confirm each Q5 item:

*   `index.html` and `it/index.html` are produced (Q1). If `it/index.html` is
    missing, use two routes rendering the same layout and update this plan.
*   `404.html` and the nested PDF are copied unchanged.
*   `context.page.data['sample']` returns the YAML.
*   The layout sets `<html lang>`; `context.page.url` is `/` and `/it/`.
*   The custom tag is replaced inside the markdown body.
*   The `@client` parameter reaches the browser.
*   Record the exact build command and output folder; use them in file 9.
    (Done: `jaspr build`, `build/jaspr/`.)
*   Measure the total client JS, gzipped (done: 57.7 KB; see G9 and Q2).

**Phase 0 is done**; results are in Q1, Q2 and Q5.

### Phase 1: Project setup and content (Flutter tree still present)

#### 1. `pubspec.yaml` (Modify: rewrite)

*   **Proposed Changes**: run `flutter pub get` once first and note the
    resolved `simple_icons` version from the generated `pubspec.lock` (needed
    by file 13). Then rewrite: `name: spioc_portfolio`, `version: 2.0.0`, the
    Dart SDK constraint `jaspr create` produces, dependencies `jaspr`
    (^0.23.5), `jaspr_content` (^0.5.4), `universal_web` (^1.1.0),
    `markdown`; dev dependencies `jaspr_builder` (^0.23.5), `build_runner`,
    `build_web_compilers`, `test`, `lints`, `yaml`. `environment: sdk:
    '>=3.10.0 <3.14.0'` so a newer Dart fails with a clear message instead of
    a resolution error (Q5). Add `jaspr: mode: static`. Remove
    the `flutter:` and derry `scripts:` sections.
*   **Why**: the Flutter manifest cannot build a Jaspr app. Because `lib/`
    still holds Flutter code during Phase 1, `dart analyze` excludes the old
    folders until Phase 3 (file 2).

#### 2. `analysis_options.yaml` (Modify)

*   **Proposed Changes**: include `package:lints/recommended.yaml`; until
    Phase 3 add `analyzer: exclude:` for `lib/app/**`, `lib/constants/**`,
    `lib/core/**`, `lib/interactors/**`, `lib/models/**`, `lib/modules/**`,
    `lib/ui/**`, `lib/utils/**`, `lib/views/**`, `lib/main.dart`. Phase 3
    removes the exclusions.

#### 3. `.gitignore` (Modify)

*   **Proposed Changes**: remove `*.lock` (line 3) so `pubspec.lock` is
    committed and dependency versions are pinned for an app. Add
    `.dart_tool/` and `build/`. Add `mise.toml` with `dart = "3.13.7"`. Remove Flutter-only entries
    (`migrate_working_dir/`).

#### 4. `content/_data/profile.yaml` (Create)

*   **Proposed Changes**: the schema in "Content: where each kind of text
    lives", filled with every entry and field from `lib/models/me.dart`:
    contacts (3), technologies, soft skills, hobbies, projects (links,
    techIcons, hashtags), certifications, experiences, otherExperiences,
    educations. Dates ISO; `end: null` for open ranges; image paths point to
    the `.webp` names of file 11; icons are names of files in
    `web/icons/svg/`.

#### 5. `content/_data/en.yaml`, `content/_data/it.yaml` (Create)

*   **Proposed Changes**: the schema in the Technical Plan, filled from
    `lib/l10n/app_en.arb` and `app_it.arb`. `aboutme_intro` becomes
    `ui.intro` with `{firstName}` and `{age}` placeholders (renamed from
    `{yearsOld}`). The footer becomes one string with "Jaspr" in place of
    "Flutter". `aboutme_projects_portfolio_description` is rewritten to say
    the site is built with Jaspr and `jaspr_content` (it mentions Flutter,
    Provider and MVVM today). Keys not carried over: `generic_error`,
    `notfoundview_*` (go into `404.html`).

#### 6. `content/index.md`, `content/it/index.md` (Create)

*   **Proposed Changes**: the page skeleton in the Technical Plan. Titles:
    "Simone Pio Caronia | Mobile & AI Engineer" (role from `me.dart`) and the
    same in Italian. Descriptions: one sentence each, written new (today's is
    "Portfolio website 🧑🏽‍💻."). Section headings use the `ui.sections`
    texts, written as raw `<h2 id>`.

#### 7. `test/content_parity_test.dart` (Create)

*   **Proposed Changes**: load `en.yaml` and `it.yaml` with `package:yaml`,
    flatten to dotted key paths, expect equal sets (print the difference on
    failure). For each list in `profile.yaml` that has a top-level map of the
    same name in the locale files (`softSkills`, `hobbies`, `projects`,
    `experiences`, `otherExperiences`, `educations`), expect every `id` to be
    present in both. Lists without a locale map are skipped.

### Phase 2: Site code and assets (Flutter tree still present)

First step of Phase 2: delete `web/index.html` and `web/flutter_bootstrap.js`.
`jaspr build` copies everything in `web/` into the output, so Flutter's
`index.html` would overwrite the generated page. Their head tags are already in
the layout plan (file 17) and git keeps the originals.

#### 8. `lib/main.server.dart`, `lib/main.client.dart` (Create)

*   **Proposed Changes**: server: `Jaspr.initializeApp(options:
    defaultServerOptions)` then `runApp(ContentApp.custom(loaders:
    [FilesystemLoader('content')], configResolver: PageConfig.all(dataLoaders:
    [FilesystemDataLoader('content/_data')], parsers: [MarkdownParser()],
    components: [<files 17-18>], layouts: [PortfolioLayout()])))`. No template
    engine. Client: `Jaspr.initializeApp(options: defaultClientOptions)`,
    `runApp(const ClientApp())`. The generated `*.options.dart` files are
    committed if `jaspr create` commits them.

#### 9. `.github/workflows/build_and_deploy.yml` (Modify: rewrite)

*   **Proposed Changes**: as in "Deploy and versioning":
    *   `on: push: branches: [main]`, `pull_request: branches: [main]`,
        `workflow_dispatch`.
    *   `concurrency: group: pages, cancel-in-progress: false`.
    *   `build`: `actions/checkout@v4`, `dart-lang/setup-dart@v1` with `sdk: 3.13.7`,
        `dart pub get`, `dart pub global activate jaspr_cli 0.23.5`,
        `dart analyze`, `dart test`, `jaspr build`,
        `actions/upload-pages-artifact@v3` with `path: build/jaspr`.
    *   `deploy`: `needs: build`, `if: github.ref == 'refs/heads/main'`,
        `environment: github-pages`, `permissions: pages: write, id-token:
        write`, `actions/deploy-pages@v4`.
    *   `release`: `needs: deploy`, `if: github.ref == 'refs/heads/main'`,
        `permissions: contents: write`, `env: GH_TOKEN: ${{ github.token }}`;
        steps: checkout; `VERSION=$(grep '^version:' pubspec.yaml | sed
        's/version: *//')`; fail unless it matches `^[0-9]+\.[0-9]+\.[0-9]+$`;
        if `git ls-remote --tags origin "v$VERSION"` is empty: `git tag
        "v$VERSION" && git push origin "v$VERSION" && gh release create
        "v$VERSION" --generate-notes`; else print "tag exists, skipping".
    *   Removed: the PAT clone, `cp -r -f`, derry, `GH_USERNAME`/`GH_EMAIL`.

#### 10. `web/fonts/*.woff2` (Create, 4 files)

*   **Proposed Changes**: convert `BebasNeue-Regular`,
    `FiraSansCondensed-Regular`, `-SemiBold`, `-Bold` from TTF to WOFF2 with
    `fonttools` (`pyftsubset <font> --flavor=woff2 --unicodes='*'`, no
    subsetting). `@font-face` with `font-display: swap` in `styles.css`;
    preload only Bebas Neue.

#### 11. `web/images/*.webp` (Create, 18 files)

*   **Proposed Changes**: convert each of the 18 JPGs in `assets/imgs/` with
    `cwebp -q 80`, same base names. Every `<img>` gets `width` and `height`
    (the source pixel size); all except the two hero photos get
    `loading="lazy"`.

#### 12. `web/assets/assets/pdfs/simone_pio_caronia_cv.pdf`, `web/404.html` (Create)

*   **Proposed Changes**: the CV, copied from `assets/pdfs/`, is the only copy
    (G5; `<CvLink/>` links to this path). `404.html` is a standalone page with
    inline CSS (same fonts and colours), the English `notfoundview_*` texts,
    and links to `/` and `/it/`.

#### 13. `web/icons/svg/*.svg` (Create, 23 files)

*   **Proposed Changes**:
    *   16 brand icons from the Simple Icons release that the `simple_icons`
        version noted in file 1 was generated from (stated in that package's
        changelog): cisco, dart, databricks, docker, firebase, flutter, git,
        github, githubactions, instagram, kotlin, linkedin, nodedotjs,
        oracle, python, swift. If a brand is missing in that release, take it
        from the last release that has it.
    *   7 UI icons from Material Symbols (Apache 2.0): business, dark_mode,
        light_mode, download, language, map, school.
    *   Section components read the SVG file at build time and inline it, so
        it takes `currentColor`.

#### 14. `web/favicon.png`, `web/icons/*.png`, `web/manifest.json` (Keep; Modify manifest)

*   **Proposed Changes**: keep the icon files. In `manifest.json`, set
    `start_url` to `/`, make every icon path root-absolute (`/icons/...`), and
    remove Flutter-specific fields.

#### 15. `web/styles.css` (Create)

*   **Proposed Changes**: everything in "Styling" in the Technical Plan:
    theme variables under `[data-theme="dark"]` / `[data-theme="light"]`
    (with the accent hex values captured from the live site), the breakpoints
    and paddings from `dimens.dart`, the type scale, the hero photo swap and
    ring keyframes (also on hobby images), the theme-button icon swap, and a
    `prefers-reduced-motion` block that stops all animation. No confetti
    rules.

#### 16. `web/theme.js` (Create)

*   **Proposed Changes**: on click of `#theme-toggle`, flip `data-theme` on
    `<html>`, save `localStorage.theme`, and set `aria-label` from the
    button's `data-label-dark` / `data-label-light` attributes.

#### 17. `lib/layout/portfolio_layout.dart` (Create)

*   **Proposed Changes**: `PortfolioLayout extends PageLayoutBase`, `name =>
    'portfolio'`.
    *   `buildHead(page)`: `yield* super.buildHead(page)`; canonical
        (`https://spioc999.github.io` + `page.url` + `/`, no extra slash for
        `/`); three absolute `hreflang` links
        (`https://spioc999.github.io/`, `.../it/`, `x-default` → `/`); `og:locale`, `og:url`; favicon,
        apple-touch icons and manifest (all root-absolute, copied from the
        current `web/index.html`); preload of `/fonts/BebasNeue-Regular.woff2`;
        `/styles.css`; `/theme.js` with `defer`; the inline theme script with
        the three-step lookup from the Technical Plan, wrapped in `try/catch`.
    *   `buildBody(page, child)`: (`<html lang>` is set by `jaspr_content` from
        frontmatter `lang`; the layout does not set it); nav (anchors, theme button with both icons and
        the two `data-label-*` texts, `<a href=alternate hreflang>` with
        `ui.languageLink`); hero (name, role, the two stacked photos with the
        ring, contact icons); `<main>` with `child`; footer (`ui.footer`).

#### 18. `lib/components/*.dart` (Create, 10 files)

*   **Proposed Changes**: server-only components, each registered as
    `CustomComponent(pattern: '<Name>', ...)` in file 8:
    *   `intro.dart` (`<Intro/>`): renders `Birthday(dob:, introTemplate:,
        firstName:, birthdayLine:)` from `profile.yaml` and `ui.*`.
    *   `cv_link.dart`: a download-icon link to `profile.cv`, `target=_blank`,
        text `ui.downloadCv`.
    *   `tech_stack.dart`, `certifications.dart`: icon + name chips.
    *   `soft_skills.dart`: emoji + translated label.
    *   `hobbies.dart`: image with ring + translated label.
    *   `projects.dart`: title, translated description (markdown), link
        buttons with translated labels, tech icons, `#hashtags`, and a final
        link to `profile.projectsUrl` with `ui.viewMore`.
    *   `experiences.dart`: `experiences`, then an `ui.otherExperiences`
        heading and `otherExperiences`; each item: logo, role, company link,
        place (`places[locality]`), working type label, period, description.
    *   `education.dart`: logo, degree, institute link, place, period, grade
        (`ui.grade: <grade>`), description.
    *   `data.dart`: helpers `profile(context)`, `strings(context)`
        (`page.data[page.data.page['lang']]`), `markdownToHtml(String)`, and
        `inlineSvg(String name)`.
    *   Lists keep the order of `me.dart` (already newest first).

#### 19. `lib/content/format_period.dart` (Create)

*   **Proposed Changes**: `String formatPeriod(DateTime start, DateTime? end,
    String lang, String present)`, implementing the rule in "Period format"
    with the fixed en/it month table. Pure Dart, no imports from Jaspr.

#### 20. `lib/content/birthday_info.dart` (Create)

*   **Proposed Changes**: `({int age, bool isBirthday}) birthdayInfo(DateTime
    dob, DateTime now)`: `age` is `now.year - dob.year`, minus 1 if
    `(now.month, now.day)` is before `(dob.month, dob.day)`; `isBirthday` is
    `now.month == dob.month && now.day == dob.day`. A 29 February birthday
    counts as 28 February in non-leap years. Pure Dart, so `dart test` runs it
    on the VM.

#### 21. `lib/components/birthday.dart` (Create)

*   **Proposed Changes**: `@client class Birthday extends StatefulComponent` (imports
    `package:universal_web/web.dart` and `.../js_interop.dart`, and wraps
    every browser call in `if (kIsWeb)`)
    with `final String dob` (ISO), `final String introTemplate`, `final String
    firstName`, `final String birthdayLine`. Renders a `<p>` with the template
    filled using `birthdayInfo(dob, DateTime.now())` (build day on the server,
    local day in the browser). In the browser, if `isBirthday`: insert a
    `<style id="confetti-style">` with the confetti keyframes and `.confetti`
    rules (a string constant in this file), and render `birthdayLine` as a
    `<button>`. On click, unless `matchMedia('(prefers-reduced-motion:
    reduce)')` matches: append 50 `<span class="confetti">` to a fixed
    container with random `left` (0-100 vw), `--hue` (0-360), delay (0-0.6 s)
    and duration (2-3.5 s); remove each on `animationend`.

#### 21b. `web/birthday.js` (Create only if Phase 0 chose the fallback)

*   **Proposed Changes**: same behaviour as file 21 in plain JS. `Intro` then
    renders a plain `<p data-dob data-template data-first-name
    data-birthday-line>` with the build-day sentence, and the layout loads
    `/birthday.js` with `defer`. Files 8 (client part) and 21 are not created.

#### 22. `test/birthday_info_test.dart` (Create)

*   **Proposed Changes**: with `dob = 1999-10-20`:
    *   `now = 2026-10-19` → `(age: 26, isBirthday: false)`;
    *   `now = 2026-10-20` → `(27, true)`;
    *   `now = 2026-10-21` → `(27, false)`;
    *   `now = 2026-12-31` → `(27, false)`.

    With `dob = 2000-02-29`: `now = 2027-02-28` → `(27, true)`; `now =
    2028-02-29` → `(28, true)`.

#### 23. `test/format_period_test.dart` (Create)

*   **Proposed Changes**:
    *   en, 2021-03 → 2021-09: `MAR - SEP 2021`.
    *   en, 2020-10 → 2021-02: `OCT 2020 - FEB 2021`.
    *   en, 2023-01 → open: `JAN 2023 - PRESENT`.
    *   it, 2021-05 → 2021-07: `MAG - LUG 2021`.
    *   it, 2023-01 → open: `GEN 2023 - PRESENTE`.

#### 24. `docs/lighthouse.md` (Create)

*   **Proposed Changes**: one table: date, Lighthouse version (12), URL,
    mobile and desktop scores for Performance, SEO, Accessibility. Rows:
    baseline (live Flutter site, recorded at the start of Phase 1), go/no-go
    (`jaspr build` output served locally with `npx serve <output folder>`),
    after cutover (live site). Commands used: `npx lighthouse@12 <url>
    --only-categories=performance,seo,accessibility` and the same with
    `--preset=desktop`.

#### 25. `README.md` (Modify: rewrite)

*   **Proposed Changes**: what the site is; `jaspr serve` to run, the build
    command to build; the content rules (prose in markdown, lists in YAML, en
    and it key paths must match, checked by `dart test`); that Dart 3.13.7 is required
    (`mise install`, with the line to add to `~/.zshrc`); how deploy and
    releases work (bump `version` in `pubspec.yaml` to get a release).

### Phase 3: Remove Flutter (last commit before merge)

#### 26. `lib/**` Flutter code (Delete, 86 files)

*   **Proposed Changes**: delete `lib/main.dart`, `lib/app/`,
    `lib/constants/`, `lib/core/`, `lib/interactors/`, `lib/l10n/`,
    `lib/models/`, `lib/modules/`, `lib/ui/`, `lib/utils/`, `lib/views/`. Their
    content was moved in Phases 1-2. Nothing else is ported (Non-Goal: Flutter
    architecture). Remove the analyzer exclusions from file 2.

#### 27. `l10n.yaml`, `.metadata`, `.vscode/launch.json`, `.vscode/mvvm.code-snippets` (Delete)

*   **Proposed Changes**: delete; they configure Flutter localization, Flutter
    tooling and the MVVM snippets.

#### 28. (moved to the start of Phase 2: `web/index.html`, `web/flutter_bootstrap.js`)

#### 29. `assets/`, `fonts/` (Delete)

*   **Proposed Changes**: delete; converted copies live in `web/` (files 10-12).

### As built (2026-12-13)

Phases 0-3 are implemented on `feat/to-jaspr-website`. Differences from the
plan above:

*   **Fewer files.** The section components are one file
    (`lib/components/sections.dart`) plus `lib/components/data.dart` (helpers:
    `Ctx`, `el`, `icon`, `image`, `markdown`, `sectionRow`); `Intro` is in
    `sections.dart`. Each section component renders its own `<h3>`; the
    markdown holds only the three `<h2>` headings. `<CvLink/>` comes before
    `<Intro/>` (as on the Flutter site).
*   **Theme CSS off.** `ContentApp(theme: const ContentTheme.none())` removes
    the default styles; the page body is still wrapped in `section.content`.
*   **Icons.** 16 brand icons from `simple-icons@10.1.0` and 4 UI icons
    (`dark_mode`, `light_mode`, `language`, `download`) from
    `@material-design-icons/svg@0.14.13`, 20 files. The three fallback icons
    (`business`, `school`, `map`) are not used by any entry and were dropped.
*   **Fonts are subset** to Latin and Latin-1 with `pyftsubset` (about 19 KB
    per Fira weight, 11.5 KB for Bebas Neue, down from 140 KB per Fira weight).
    This was needed for mobile Performance (76 → 97).
*   **Images.** Hero photos 560 px wide, hobby photos 320 px, logos 160 px; the
    first hero photo has `fetchpriority="high"`, the second is lazy and low.
    `web/images/og.jpg` (1200 px) is the Open Graph image.
*   **Language link** shows the target code (`EN` on `/it/`, `IT` on `/`),
    from `ui.languageLabel`.
*   **Theme toggle** (`web/theme.js`) only flips `data-theme` and saves
    `theme`; the button's label is static (`ui.themeTooltip`).
*   **Tests:** `content_parity_test.dart`, `format_period_test.dart`,
    `birthday_info_test.dart` (13 tests).
*   **Lighthouse** (`docs/lighthouse.md`): mobile 97, desktop 100;
    Accessibility, Best Practices and SEO 100 on both pages. Measure with a
    compressing server (`npx serve`), not `python3 -m http.server`.
*   **Not done yet:** `docs/cutover.md` was dropped (the Cutover section above
    is the runbook); the workflow has not run on GitHub; the cutover itself
    (repo renames, merge to `main`) has not been done.

### Verification Plan

*   **Build**: the Phase 0 build command succeeds; the output folder contains
    `index.html`, `it/index.html`, `404.html`,
    `assets/assets/pdfs/simone_pio_caronia_cv.pdf`, `images/`, `fonts/`.
*   **Unit tests**: `dart test` (parity, birthday, period) passes, locally and
    in the PR's `build` job.
*   **Static analysis**: `dart analyze` reports no issues, without exclusions
    after Phase 3.
*   **Manual checks before merge** (`jaspr serve`):
    *   with JavaScript disabled, both pages show all text;
    *   view source shows `lang`, title, description, canonical, three
        `hreflang` links, and only root-absolute `href`s in `<head>`;
    *   the W3C validator reports no errors on both pages;
    *   theme persists across reload with no flash; a hand-set
        `flutter.themeMode` of `"\"light\""` is honoured;
    *   with the system clock on 20 October the birthday line and confetti
        appear; on 19 October they do not; with reduced motion on, nothing
        animates;
    *   periods match the Flutter site entry by entry.
*   **Go/no-go**: the local Lighthouse run in `docs/lighthouse.md` meets G3.
*   **Cutover**: the acceptance checks in Cutover step 7.

--------------------------------------------------------------------------------

*Drafted with EGM*
