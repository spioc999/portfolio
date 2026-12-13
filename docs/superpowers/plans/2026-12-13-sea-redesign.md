# Sea redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restyle the Jaspr portfolio with the "Sea" look: blue and sand palette, a name-and-portrait hero with a strip of hobby tiles, shorter copy.

**Architecture:** Edit in place. Palette and layout live in `web/styles.css`; the hero is built in `lib/layout/portfolio_layout.dart`; section components in `lib/components/` lose their emoji and card chrome. Copy is in `content/_data/{en,it}.yaml`.

**Tech Stack:** Jaspr 0.23.5 + jaspr_content 0.5.4, Dart 3.13.7 (run everything as `mise x -- dart ...`), plain CSS.

**Spec:** `docs/superpowers/specs/2026-12-13-sea-redesign-design.md`

## Global Constraints

- Work on branch `feat/redesign-sea`. Never add `Co-Authored-By` or `Claude-Session` lines to commit messages. Do not push or merge without asking.
- Palette: dark bg `#0c2b3b`, panel `#1d4a60`, text `#f3ecdc`; light bg `#f3ecdc`, text `#0c2b3b`; lemon `#f2c230` only as a fill (CV button, small marks), always with `#0c2b3b` text on it. Tune only to reach WCAG AA (4.5:1 text).
- Fonts stay Bebas Neue + Fira Sans Condensed (no new font files).
- Keep: EN + IT pages, light/dark with no flash, `flutter.themeMode` fallback in `_themeScript`, birthday age and confetti, CV path `/assets/assets/pdfs/simone_pio_caronia_cv.pdf`, reduced-motion support, content readable without JavaScript, `dart test` en/it key parity.
- Lighthouse: mobile Performance 90+, Accessibility, Best Practices and SEO 100, on `/` and `/it/`.
- Spec refinement (decided here): the focus ring and accent-coloured text use `--mark` (text-safe), not lemon, because lemon on sand fails contrast.

## Review Focus

1. Light theme: every text/background pair passes 4.5:1 (lemon cannot be text on sand). Pinned in Task 1.
2. A 320 px wide phone: no horizontal scroll, name does not overflow (Italian included). Task 2.
3. Italian copy is longer: hero sentence and tiles still wrap cleanly. Task 4.
4. No JavaScript, and `prefers-reduced-motion`: one photo shows, nothing animates, content is all there. Task 2.
5. Hero photo and tiles reserve space (no layout shift; CLS stays at 0). Task 2.

---

### Task 1: Palette and contrast test

**Files:**
- Modify: `web/styles.css` (the three theme blocks at the top, and every `color: var(--accent)` / `outline` use)
- Modify: `lib/layout/portfolio_layout.dart` (`theme-color` meta `#141218` becomes `#0c2b3b`)
- Create: `test/contrast_test.dart`

**Interfaces:**
- Produces: CSS custom properties in all three theme blocks (`:root`, `:root:not([data-theme="light"])` inside the dark media query, `:root[data-theme="dark"]`): `--bg`, `--panel`, `--fg`, `--muted`, `--accent` (lemon fill), `--on-accent`, `--mark` (text-safe accent). Later tasks use `var(--panel)`, `var(--mark)`, `var(--accent)`, `var(--on-accent)`.

- [ ] **Step 1: Write the failing test** `test/contrast_test.dart`. Helpers: `Map<String, String> themeVars(String css, String selector)` (finds the `{...}` block after the exact selector text and returns its `--name: #hex` pairs) and `double ratio(String hexA, String hexB)` (WCAG relative-luminance ratio). Test `'text pairs reach 4.5:1 in every theme'` loops over the selectors `:root {` (light), `:root:not([data-theme="light"])` (dark, media), `:root[data-theme="dark"]`, and asserts `ratio` of `--fg/--bg`, `--muted/--bg`, `--mark/--bg`, `--mark/--panel`, `--on-accent/--accent` is at least 4.5, with the pair name as the `reason`.
- [ ] **Step 2:** Run `mise x -- dart test test/contrast_test.dart`. Expected: FAIL (variables missing).
- [ ] **Step 3: Rewrite the theme blocks** with the Global Constraints values. Light `--mark` is a sea blue (start at `#1f6f8b`, darken until the test passes); dark `--mark` is `#f2c230`. `--muted` is the text colour at about 80 % (pick hexes that pass). Drop the unused variables (`--ring-a`, `--ring-b`, `--logo-*`, `--nav-line`, `--line`, `--foot-line`) and replace their uses with `--fg`, `--muted` or `--panel` as fits. Replace `color: var(--accent)` and the focus outline with `var(--mark)`.
- [ ] **Step 4:** Run the contrast test. Expected: PASS. Run `mise x -- dart test`; Expected: all pass.
- [ ] **Step 5: Commit** `feat: sea palette with a contrast test`.

### Task 2: Hero with portrait, CV button and hobby tiles

**Files:**
- Modify: `lib/layout/portfolio_layout.dart` (hero block in `buildBody`)
- Modify: `lib/components/data.dart` (add `hobbyStrip`)
- Modify: `lib/components/sections.dart` (delete `CvLink` and its `contentComponents` entry)
- Modify: `content/index.md`, `content/it/index.md` (delete `<CvLink/>`)
- Modify: `content/_data/profile.yaml` (reorder `hobbies` so the first four ids are `sea`, `trumpet`, `basketball`, `lego`)
- Modify: `web/styles.css` (hero rules; remove `.avatar`, `.short`, `.cv`, ring conic-gradient and `spin`)

**Interfaces:**
- Consumes: `image(...)`, `extLink(...)`, `icon(...)` from `data.dart`; `ui['heroLine']` (added in Task 4; use a temporary placeholder string in both locale files now so parity holds).
- Produces: `Component hobbyStrip(Map profile, Map labels)` in `data.dart`: a `<ul class="strip">` of the first four hobbies, each `<li>` with a square `image(src, label-less alt '', 160)` and the label text.

- [ ] **Step 1:** Add `ui.heroLine` placeholder to `en.yaml` and `it.yaml`; run `mise x -- dart test` (parity passes).
- [ ] **Step 2: Implement the hero** in `buildBody`: `section.hero` containing `div.hero-text` (h1 name as today, `p.hero-role`, `p.hero-line` with `ui['heroLine']`, the CV `extLink` with class `button`, the contacts list) and `div.portrait` holding the two cross-fading photos in a 3:4 frame with `aspect-ratio` set in CSS so space is reserved; then `hobbyStrip(profile, t['hobbies'] as Map)` under both.
- [ ] **Step 3: CSS.** Mobile: single column, order name, line, button, portrait, strip. From 900 px: two columns `1.5fr 1fr`, text left-aligned, `align-items: end`. Name uses `clamp(64px, 14vw, 140px)`. `.button` gets `background: var(--accent); color: var(--on-accent); border: 0`. `.strip` is a 4-column grid (2 columns under 480 px), tiles `aspect-ratio: 1`, `object-fit: cover`, panel-coloured label bar. Keep `.photos img` swap animation; reduced motion shows only the first photo.
- [ ] **Step 4: Verify.** `mise x -- dart analyze` (no issues), `mise x -- dart test` (pass), build `mise x -- dart pub global run jaspr_cli:jaspr build --sitemap-domain https://spioc999.github.io`, then check with Playwright at 320, 390 and 1280 px wide, light and dark: no horizontal scroll (`document.documentElement.scrollWidth <= innerWidth`), screenshot each.
- [ ] **Step 5: Commit** `feat: new hero with portrait and hobby tiles`.

### Task 3: Sections restyle

**Files:**
- Modify: `web/styles.css` (page sections, rows, chips, cards, entries, footer, nav)
- Modify: `lib/components/sections.dart` (`SoftSkills`, `Hobbies`)
- Modify: `content/_data/profile.yaml` (delete `emoji` from `softSkills`)

**Interfaces:**
- Consumes: Task 1 variables, Task 2 `hobbyStrip` (so `Hobbies` shows only `skip(4)`).
- Produces: nothing for later tasks.

- [ ] **Step 1: `SoftSkills`** renders one `<p class="quiet">` of the translated labels joined by `, ` (no chips, no emoji, no `_chip` lead). **`Hobbies`** renders one `<p class="quiet">` with the labels of `hobbies.skip(4)` the same way, and no photo ring (delete `.ring`, `.hobbies` CSS). Update `sections.dart` imports if now unused.
- [ ] **Step 2: CSS.** Section `h2` left-aligned, size `calc(var(--headline) * 1.4)`, a short `var(--accent)` bar under it; `.row-title` left-aligned; `.card` and `.chip` use `--panel` backgrounds and no hard borders; `.item` rows use a `var(--muted)` hairline between entries; nav: solid `--panel` bar, logo box in `--accent` with `--on-accent` text. Delete dead rules (`.emoji`, `.ring`, `.hobbies`).
- [ ] **Step 3: Verify** as in Task 2 Step 4, plus `grep -c 'class="emoji"' build/jaspr/index.html` prints 0 for both pages.
- [ ] **Step 4: Commit** `feat: restyle the sections`.

### Task 4: Copy (EN and IT)

**Files:**
- Modify: `content/_data/en.yaml`, `content/_data/it.yaml` (`ui.intro`, `ui.heroLine`, `ui.footerAfter`)

**Interfaces:**
- Consumes: the Birthday component's template placeholders `{firstName}` and `{age}` (keep both in `ui.intro`).

- [ ] **Step 1:** Invoke the `unslop:unslop` skill (Write mode). Draft `ui.heroLine` (one sentence: role, Flutter and AI, Sicily to Rome) and a shorter `ui.intro` (two short paragraphs, facts from `profile.yaml` and the experience entries only: no invented years, employers or numbers). Remove the emoji from `footerAfter` and keep `birthdayLine`.
- [ ] **Step 2:** Show the EN and IT text to Simone and wait for approval or edits. Do not commit before that.
- [ ] **Step 3:** Run `mise x -- dart test` (parity passes) and rebuild; check at 320 px that the Italian hero wraps without overflow.
- [ ] **Step 4: Commit** `feat: shorter copy in English and Italian`.

### Task 5: Verification and handoff

**Files:**
- Modify: `docs/lighthouse.md` (new numbers)

- [ ] **Step 1:** Invoke `superpowers:verification-before-completion`. Run `mise x -- dart analyze`, `mise x -- dart test`, a clean build, and the SEO greps from the CI step against `build/jaspr`.
- [ ] **Step 2:** Serve `build/jaspr` with `npx serve` (it compresses) and run `npx -y lighthouse@12` for mobile and desktop on `/` and `/it/`. Expected: mobile Performance 90+, other categories 100, CLS 0. Fix and rerun if not.
- [ ] **Step 3:** Check no-JS (Playwright with JavaScript disabled: hero, intro, experience all present), reduced motion (`browser_emulate_media`: one photo, no animation), and the birthday line (run with a faked date of 20 Oct in the browser console to see the line and confetti).
- [ ] **Step 4:** Add the new Lighthouse numbers to `docs/lighthouse.md`; commit `docs: lighthouse numbers for the Sea redesign`.
- [ ] **Step 5:** Ask Simone before pushing the branch and opening the PR.
