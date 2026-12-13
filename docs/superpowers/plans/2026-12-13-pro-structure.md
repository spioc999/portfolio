# Professional Structure Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Reorder the page around Experience, give it a new hero, top bar, timeline and footer, and make dark the default theme.

**Architecture:** Edit in place. The page order lives in `content/index.md` and `content/it/index.md`; section components in `lib/components/sections.dart` drop the old "title left" rows; the bar, hero and footer are built in `lib/layout/portfolio_layout.dart`; everything visual is in `web/styles.css`; `web/motion.js` only changes its reveal selector.

**Tech Stack:** Jaspr 0.23.5 + jaspr_content 0.5.4 (run as `mise x -- dart ...`), plain CSS, existing `web/motion.js`.

**Spec:** `docs/superpowers/specs/2026-12-13-pro-structure-design.md`

## Global Constraints

- Work on branch `feat/interactive-sea` (this work builds on it). Never add `Co-Authored-By` or `Claude-Session` lines to commit messages. Do not push or merge without asking.
- Dark palette, exact values: `--bg #0a0d14`, `--panel #121826`, `--fg #e8ecf5`, `--muted #a9b3c9`, `--mark #6c86ff`, `--on-mark #0a0d14`, `--accent #ffb020`, `--on-accent #141a2b`, `--deep #05070c`. Light theme values stay as they are. Tune only to reach 4.5:1.
- Section order and ids, in both languages: `experience`, `projects`, `skills`, `education`, `about`.
- With no saved theme the page is dark, ignoring the system setting; the saved `theme` key and the `flutter.themeMode` fallback still win.
- Keep: EN + IT, `dart test` key parity, birthday and confetti, CV path `/assets/assets/pdfs/simone_pio_caronia_cv.pdf`, readable without JavaScript, reduced motion, print shows everything, the motion layer (name ripple, portrait tilt, dive, reveals).
- Copy does not change; the only new key is `ui.sections.skills` (Skills / Competenze) in both `en.yaml` and `it.yaml`.
- Lighthouse mobile: Performance 90+, the other three 100, CLS 0, on `/` and `/it/`.

## Review Focus

1. A first visit with a light system theme and no saved choice shows dark, and the toggle still reaches light and remembers it.
2. 320 px phone, Italian: the top bar (links, language, theme, CV) does not overflow or hide the CV link; the hero fits and the name does not overflow.
3. Every `#id` link in the bar lands on its section with the heading visible below the sticky bar.
4. With JavaScript off and in print: all sections visible, in the same order.
5. After the wrappers change, reveals still mark only below-the-fold blocks and never hide a block that JS did not mark.

---

### Task 1: Dark-first theme

**Files:**
- Modify: `web/styles.css` (theme blocks, theme-icon rules)
- Modify: `lib/layout/portfolio_layout.dart` (`_themeScript`, `theme-color` meta stays `#0a0d14`)
- Modify: `test/contrast_test.dart`

**Interfaces:**
- Produces: `:root` holds the dark values; `:root[data-theme="light"]` holds the light values; no `prefers-color-scheme` block. Later tasks use the same custom property names as today (`--bg`, `--panel`, `--fg`, `--muted`, `--mark`, `--on-mark`, `--accent`, `--on-accent`, `--deep`).

- [ ] **Step 1: Change the test first.** In `test/contrast_test.dart` replace the `themes` map with `{'dark': ':root {', 'light': ':root[data-theme="light"]'}` (the first `:root {` in the file must be the theme block). Run `mise x -- dart test test/contrast_test.dart`. Expected: FAIL for `dark` (the current first `:root` block holds light values and the new dark tokens are missing).
- [ ] **Step 2: Rewrite the theme blocks** with the Global Constraints values, dark in `:root`, light in `:root[data-theme="light"]`. Replace the three-way theme-icon rules with: `.icon-light { display: none }` and `:root[data-theme="light"] .icon-dark { display: none }` and `:root[data-theme="light"] .icon-light { display: inline }`.
- [ ] **Step 3: Change `_themeScript`** so the fallback after `flutter.themeMode` is `'dark'` instead of the `matchMedia` check.
- [ ] **Step 4: Run `mise x -- dart test`.** Expected: all pass.
- [ ] **Step 5: Verify with Playwright** (`browser_emulate_media` colorScheme light, clear localStorage, reload): `document.documentElement.dataset.theme === 'dark'`; click `#theme-toggle`: becomes `light` and survives a reload.
- [ ] **Step 6: Commit** `feat: dark theme by default`.

### Task 2: Page order and section markup

**Files:**
- Modify: `content/index.md`, `content/it/index.md` (order and ids as in Global Constraints; headings keep their current text, add `Skills` / `Competenze` as the `skills` heading)
- Modify: `content/_data/en.yaml`, `content/_data/it.yaml` (`ui.sections.skills`)
- Modify: `lib/components/sections.dart`, `lib/components/data.dart`
- Create: `test/structure_test.dart`

**Interfaces:**
- Produces: `sectionRow` is removed. Components now return `el('div', classes: 'block', ...)` content only (the `h2` comes from the markdown). `Skills` is a new tag `<Skills/>` that renders two labelled groups, each `div.group > h3.group-title + ul.chips`, using `ui.sections.techStack` and `ui.sections.certifications` as labels. `<TechStack/>` and `<Certifications/>` tags are removed from the markdown (their classes may stay private). `Hobbies` renders `hobbyStrip(...)` (first four hobbies, as today) followed by the remaining hobbies as a `p.quiet`. `Intro` and `SoftSkills` stay and are used under About.
- Produces: `hobbyStrip` stays in `data.dart` and is no longer called from the layout (Task 3 removes that call).

- [ ] **Step 1: Write the failing test** `test/structure_test.dart`: `section order is the same in both languages` reads both markdown files, collects `<h2 id="...">` ids in order, and expects each to equal `['experience', 'projects', 'skills', 'education', 'about']`. Run it. Expected: FAIL (current order starts with `about`).
- [ ] **Step 2: Reorder both markdown files**: `Experience` then `<Experiences/>`; `Projects` then `<Projects/>`; `Skills` then `<Skills/>`; `Education` then `<Education/>`; `About me` then `<Intro/>`, `<SoftSkills/>`, `<Hobbies/>`. Section titles for Projects and the About sub-blocks come from the markdown headings and `ui.sections`; sub-blocks without an `h2` use `h3.group-title` from `ui.sections.softSkills` and `ui.sections.hobbies`.
- [ ] **Step 3: Update the components** to the interfaces above; add the `skills` key to both yaml files.
- [ ] **Step 4: Run `mise x -- dart test` and `dart analyze`.** Expected: all pass (the parity test confirms both yaml files have `skills`).
- [ ] **Step 5: Build** with `jaspr build` and check `grep -o '<h2 id="[a-z]*"' build/jaspr/index.html build/jaspr/it/index.html`: the five ids in order in each file.
- [ ] **Step 6: Commit** `feat: put experience first and move personal sections to the end`.

### Task 3: Top bar, hero and footer

**Files:**
- Modify: `lib/layout/portfolio_layout.dart` (`buildBody`)
- Modify: `web/styles.css` (nav, hero, footer, `.button`)
- Modify: `web/motion.js` only if a selector it uses disappears (`.hero`, `.name .ch`, `.portrait`, `.hero .button` must still resolve)

**Interfaces:**
- Consumes: Task 1 tokens; Task 2 ids.
- Produces markup: `header.nav` with `a.logo`, `nav.links` (Experience `#experience`, Projects `#projects`, Skills `#skills`, About `#about`, labels from `ui.sections`), `div.tools` (language link, theme button, `a.button.compact` to the CV). `section.hero` with `div.hero-text` (h1 name with the letter spans unchanged, `p.hero-role`, `p.hero-line`, `ul.contacts`) and `div.portrait` (two photos). No `hobbyStrip` here. `footer` with `ul.contacts`, a CV link (`ui.downloadCv`) and the existing "Created with Jaspr" line.

- [ ] **Step 1: Rebuild `buildBody`** to that markup. The hero's old `.button` leaves the hero; the compact CV button is in the bar.
- [ ] **Step 2: Restyle.** Bar: sticky, `background: color-mix(in srgb, var(--bg) 85%, transparent)` with a 1px bottom border in `--panel` and `backdrop-filter: blur(8px)`; links without underline, `--muted` colour, `--fg` on hover with the amber underline from the global `a:hover`. Hero: `min-height` no more than one screen, text left aligned, name clamp about `44px` to `88px`, portrait about `220px` wide with `border-radius: 20px`, stacked below the text on phones. Footer: contacts row, CV link, existing text, `--muted`.
- [ ] **Step 3: Check the targets.** `[id] { scroll-margin-top }` must clear the bar height.
- [ ] **Step 4: Verify with Playwright** at 1280 px and at 320 px on `/it/`: no horizontal scroll (`scrollWidth <= innerWidth`), the CV button is reachable and visible in the bar, hero text and portrait are inside one screen at 1280 x 800, each nav link scrolls to a heading that is visible below the bar.
- [ ] **Step 5: Commit** `feat: new top bar, compact hero and footer`.

### Task 4: Experience timeline, projects, skills, about

**Files:**
- Modify: `web/styles.css`
- Modify: `web/motion.js` (the reveal selector: replace `.row` with `.block`, keep `.content > h2`)
- Modify: `lib/components/sections.dart` only for wrapper class names the CSS needs

**Interfaces:**
- Consumes: Task 2 markup (`.block`, `.group`, `.group-title`, `.chips`, `.cards`, `.item`, `.intro`, `.strip`).
- Produces: nothing later tasks depend on.

- [ ] **Step 1: Timeline.** `.entries` and `.item`: single column; each `.item` has a 2px left border in `--panel`, left padding, and a `::before` amber dot on the line; `.when` (period) above the role in `--muted`, small; logo, role, company, meta and bullets as today. Education items use the same style with less vertical padding. Keep the `.item:hover` highlight; do not animate items on entry.
- [ ] **Step 2: Grids.** `.cards` becomes a two-column grid (one column below 720 px). `.chips` as today. `.group + .group` gets spacing; `.group-title` is a quiet label (`--muted`, sentence case, `font-weight: 600`).
- [ ] **Step 3: About.** `.intro` lines capped at `62ch`; soft skills a quiet line; the `.strip` tiles stay a four-column gallery with the existing hover lift (labels visible).
- [ ] **Step 4: Spacing and headings.** Consistent vertical rhythm between sections (about 80 px desktop, 56 px mobile); `.content > h2` keeps its amber underline mark.
- [ ] **Step 5: Reveals.** Update the selector in `enhanceScroll` to `.content > h2, .block`; Verify with Playwright that below-the-fold `.block` and `h2` get `.pre` then `.in` on scroll, nothing above the fold is marked, and with `emulateMedia({media: 'print'})` no `.pre` element has `opacity` other than `1`.
- [ ] **Step 6: Run `mise x -- dart test` and `node --test test/`.** Expected: all pass.
- [ ] **Step 7: Commit** `feat: timeline, project grid and grouped skills`.

### Task 5: Verify, document, release

**Files:**
- Modify: `README.md` (page structure paragraph: the order, dark default, what `motion.js` reveals)
- Modify: `docs/lighthouse.md` (new numbers)
- Modify: `pubspec.yaml` (`version: 2.3.0`)

- [ ] **Step 1: Full checks.** `mise x -- dart test`, `node --test test/`, `mise x -- dart analyze`, `jaspr build`; all pass.
- [ ] **Step 2: Browser pass** with Playwright, both languages, both themes, 1280 px and 320 px, screenshots read back: nothing clipped or overlapping; JS disabled (`browser_run_code_unsafe` with `javaScriptEnabled: false` context, or equivalent): all sections visible in order; reduced motion: no animation, no dive.
- [ ] **Step 3: Lighthouse** on `npx serve build/jaspr` for `/` and `/it/`, mobile and desktop (same command as `docs/lighthouse.md`). Expected: Performance 90+, the other three 100, CLS 0. Record them. If Performance drops below 90, check the largest image in the hero first.
- [ ] **Step 4: Update README, bump the version, commit** `feat: professional structure and dark default (2.3.0)`.
