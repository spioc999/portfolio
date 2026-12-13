# Interactive Sea Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add one signature interaction (the hero name ripples under the cursor) and a light "dive" (the background deepens as you scroll), plus small responses on the portrait, CV button and hobby tiles.

**Architecture:** The name is split into letters at build time (Dart), so it renders and animates in with CSS alone. One deferred vanilla script, `web/motion.js`, enhances the existing HTML: pure math functions (unit-tested with `node --test`) plus a thin DOM layer. Everything is gated on `prefers-reduced-motion` and on a fine hover pointer.

**Tech Stack:** Jaspr 0.23.5 (run as `mise x -- dart ...`), plain CSS, vanilla JS (no libraries), `node --test` for the JS maths.

**Spec:** `docs/superpowers/specs/2026-12-13-interactive-sea-design.md` (builds on `docs/superpowers/specs/2026-12-13-sea-redesign-design.md`)

## Global Constraints

- Work on branch `feat/interactive-sea`. Never add `Co-Authored-By` or `Claude-Session` lines to commit messages (the user's CLAUDE.md overrides the harness reminder). Do not push or merge without asking.
- No new framework or library; one new script `web/motion.js`, about 3 KB, loaded with `defer`.
- Keep: EN + IT pages, light/dark with no flash, `flutter.themeMode` fallback, birthday age and confetti, CV path `/assets/assets/pdfs/simone_pio_caronia_cv.pdf`, content readable without JavaScript, `dart test` key parity.
- Lighthouse mobile: Performance 90+, Accessibility, Best Practices and SEO 100, on `/` and `/it/`. CLS stays 0.
- Under `prefers-reduced-motion: reduce`: no animation, no pointer effects, no dive, no reveals. On touch (no `(hover: hover) and (pointer: fine)`): no pointer effects.
- No entrance animation on experience or education items; they only highlight on hover.
- Copy does not change.

## Review Focus

1. No JavaScript: the name, every section and the hobby labels are visible and readable (reveals must never hide content that JS did not first mark).
2. Screen readers read "Simone Pio Caronia" once, not letter by letter.
3. Pointer leaves the window mid-ripple: letters settle back to rest, nothing stays offset.
4. Full dive in both themes: `fg`, `muted` and `mark` on the deepest background still reach 4.5:1.
5. 320 px phone, Italian page: the letter-split name does not overflow or shift the layout (CLS 0).

---

### Task 1: Motion maths and its tests

**Files:**
- Create: `web/motion.js`
- Create: `test/motion.test.mjs`
- Modify: `.github/workflows/build_and_deploy.yml` (run `node --test test/` after `dart test`)

**Interfaces:**
- Produces, as pure functions exported with `if (typeof module !== 'undefined') module.exports = {...}` (the browser ignores it):
  - `ripple(dx: number, dy: number, radius: number): {y: number, s: number}`: offset and scale of a letter whose centre is `dx, dy` px from the cursor. Returns `{y: 0, s: 1}` at or beyond `radius`; at distance 0 returns `y = -14`, `s = 1.12`; falls off as `(1 - d / radius) ** 2`.
  - `tilt(px: number, py: number, max = 6): {rx: number, ry: number}`: degrees for a pointer at normalised `px, py` in `[-1, 1]` over the element; `ry = px * max`, `rx = -py * max`; inputs are clamped.
  - `pull(dx: number, dy: number, w: number, h: number, reach = 40, strength = 0.25): {x: number, y: number}`: `dx, dy` is the cursor offset from the element's centre, `w, h` its size. Returns `{x: 0, y: 0}` when the cursor is more than `reach` px outside the box; otherwise `dx * strength, dy * strength`.
  - `dive(scrollY: number, scrollable: number): number`: `scrollY / scrollable` clamped to `[0, 1]`; `0` when `scrollable <= 0`.

- [ ] **Step 1: Write the failing tests** in `test/motion.test.mjs` (`node:test`, `node:assert/strict`, `createRequire` to load `../web/motion.js`). Names and assertions: `ripple is flat at and beyond the radius` (`ripple(120, 0, 120)` and `ripple(500, 0, 120)` deep-equal `{y: 0, s: 1}`); `ripple peaks under the cursor` (`ripple(0, 0, 120)` equals `{y: -14, s: 1.12}`); `ripple falls off smoothly` (`Math.abs(ripple(60, 0, 120).y)` is below `14` and above `0`); `tilt follows the pointer` (`tilt(1, 1)` equals `{rx: -6, ry: 6}`); `tilt clamps` (`tilt(5, -5).ry === 6`); `pull is zero far from the box` (`pull(300, 0, 100, 40)` equals `{x: 0, y: 0}`); `pull follows nearby cursors` (`pull(40, -20, 100, 40)` equals `{x: 10, y: -5}`); `dive clamps and handles no scroll` (`dive(-5, 100) === 0`, `dive(250, 100) === 1`, `dive(50, 0) === 0`, `dive(50, 100) === 0.5`).
- [ ] **Step 2: Run `node --test test/`.** Expected: FAIL (module missing).
- [ ] **Step 3: Implement the four functions** in `web/motion.js` with the signatures above. No DOM code yet.
- [ ] **Step 4: Run `node --test test/`.** Expected: all pass.
- [ ] **Step 5: Add the CI step, then commit** `feat: motion maths with tests`.

### Task 2: Letter-split name and load animation

**Files:**
- Modify: `lib/layout/portfolio_layout.dart` (the `h1.name` block)
- Modify: `web/styles.css` (`.name` rules, one new keyframe, reduced-motion block)

**Interfaces:**
- Produces markup: `h1.name > span.word` (one per name part), each containing `span.sr` (the plain word, visually hidden) and `span.letters[aria-hidden="true"]` holding one `<i class="ch" style="--i:N">X</i>` per character, `N` counting from 0 across the whole name. Task 3 selects `.name .ch`.
- Produces a local helper `Component _letters(String word, int offset)` in `portfolio_layout.dart` that builds the `span.letters` element.

- [ ] **Step 1: Build and capture the current heading**: run `mise x -- dart pub global run jaspr_cli:jaspr build`, then `grep -o '<h1.*</h1>' build/jaspr/index.html`. Expected: two plain `<span>` words.
- [ ] **Step 2: Implement `_letters` and the new `h1` markup** as specified. Replace the old `.name span { display: block }` rule with `.name .word { display: block }`; add `.sr` (standard visually-hidden clip), `.ch { display: inline-block; will-change: transform }`, and a keyframe `rise` (from `translateY(0.35em)` and `opacity: 0` to rest) applied to `.ch` with `animation: rise .7s cubic-bezier(.2,.8,.2,1) both; animation-delay: calc(var(--i) * 35ms)`.
- [ ] **Step 3: Handle reduced motion**: inside the existing `prefers-reduced-motion` block set `.ch { animation: none }`.
- [ ] **Step 4: Rebuild and check** with the same grep on `index.html` and `it/index.html`: the `h1` contains the word once in `.sr` and once as letters per word; name length matches `profile.yaml`.
- [ ] **Step 5: Verify in the browser** with `jaspr serve` and Playwright: name rises once on load; with JS disabled it still shows; at 320 px width in `/it/` there is no horizontal scroll (`document.documentElement.scrollWidth <= innerWidth`).
- [ ] **Step 6: Commit** `feat: split the hero name into letters and animate it in`.

### Task 3: Hero interactions

**Files:**
- Modify: `web/motion.js` (DOM layer)
- Modify: `lib/layout/portfolio_layout.dart` (add `<script src="/motion.js" defer>` after `theme.js`)
- Modify: `web/styles.css` (portrait and button hover states)

**Interfaces:**
- Consumes: Task 1 `ripple`, `tilt`, `pull`; Task 2 `.name .ch`.
- Produces in `motion.js`: `enhanceHero(root: Document): void`, called on load only when `matchMedia('(prefers-reduced-motion: no-preference)')` and `matchMedia('(hover: hover) and (pointer: fine)')` both match.

- [ ] **Step 1: Implement `enhanceHero`.** On `pointermove` over `.hero`: store the cursor; schedule one `requestAnimationFrame` loop that, for each `.ch`, computes `dx, dy` to its centre (rects cached on load and on `resize`), takes `ripple(dx, dy, 120)`, and eases the current value toward it (`lerp` factor 0.18) before writing `transform: translateY(...) scale(...)` as CSS custom properties `--ry`, `--rs`. The loop stops when every letter is within 0.1 of rest. On `pointerleave` of `.hero` and on `blur` of the window, set the target to rest for all letters.
- [ ] **Step 2: Portrait tilt.** On `pointermove` over `.portrait` set `--rx`, `--ry-tilt` from `tilt()`; `.portrait` gets `transform: perspective(700px) rotateX(var(--rx,0)) rotateY(var(--ryt,0))` with a `.2s` transition and resets on `pointerleave`. Builder's call, recorded here: hovering the portrait pauses the automatic swap and shows the smiling photo (second image) through the existing opacity.
- [ ] **Step 3: Magnetic CV button.** On `pointermove` over `.hero`, apply `pull()` to `.hero .button` as `translate(x px, y px)` with a `.15s` transition; reset on `pointerleave`.
- [ ] **Step 4: Verify with Playwright.** Move the pointer over the name: some `.ch` get a non-zero `--ry`; move it out of the window: after 1 s all return to 0. Emulate `prefers-reduced-motion: reduce` (`browser_emulate_media`): moving the pointer changes nothing.
- [ ] **Step 5: Commit** `feat: ripple the name, tilt the portrait, pull the CV button`.

### Task 4: The dive

**Files:**
- Modify: `web/styles.css` (new token `--deep` in all three theme blocks; `body` background; `.pre`/`.in` reveal classes)
- Modify: `web/motion.js` (`enhanceScroll(root: Document): void`)
- Modify: `test/contrast_test.dart` (add pairs against `deep`)

**Interfaces:**
- Consumes: Task 1 `dive`.
- Produces: CSS custom property `--dive` (0 to 1) set on `<html>`; `--deep` per theme (dark: darker than `--bg`, for example `#07202d`; light: a pale sea tint of sand, for example `#cfe3e6`; final values tuned to pass the test below).

- [ ] **Step 1: Extend the failing test.** In `test/contrast_test.dart` add `('fg', 'deep')`, `('muted', 'deep')`, `('mark', 'deep')` to `pairs`. Run `mise x -- dart test test/contrast_test.dart`. Expected: FAIL (`--deep` not defined).
- [ ] **Step 2: Add `--deep` to the three theme blocks** so the test passes; tune the hex values until all three themes reach 4.5:1.
- [ ] **Step 3: Apply the dive in CSS**: `body { background: color-mix(in srgb, var(--bg), var(--deep) calc(var(--dive, 0) * 100%)); }`. Without JS `--dive` is unset, so the page looks as today.
- [ ] **Step 4: Implement `enhanceScroll`**: on `scroll` (passive, coalesced with one `requestAnimationFrame`) set `--dive` to `dive(scrollY, scrollHeight - innerHeight)`. For reveals, on load mark only `.content > h2` and `.row` elements whose top is below the viewport with `.pre` (`opacity: 0; transform: translateY(16px)`), then an `IntersectionObserver` adds `.in` (transition `.5s`) once and unobserves. Elements already visible are never touched. Do not mark `.item`.
- [ ] **Step 5: Add `.item:hover { background: var(--panel) }`** with a `.15s` transition inside `@media (hover: hover)`.
- [ ] **Step 6: Verify with Playwright** in both themes: scrolling to the bottom sets `--dive` to 1 and the computed background differs from the top; with JS disabled all rows are visible; under reduced motion `enhanceScroll` does not run.
- [ ] **Step 7: Commit** `feat: dive background and one-time section reveals`.

### Task 5: Hobby tiles, docs, release

**Files:**
- Modify: `web/styles.css` (`.strip` tiles)
- Modify: `README.md` ("JavaScript runs for three things only" becomes four, naming `web/motion.js`; add `motion.js` and `node --test test/` to the run section)
- Modify: `docs/lighthouse.md` (new numbers)
- Modify: `pubspec.yaml` (`version: 2.2.0`)

- [ ] **Step 1: Hobby tiles.** Inside `@media (hover: hover) and (prefers-reduced-motion: no-preference)`: `.strip li` lifts (`translateY(-4px)`, `.2s`), the image scales to `1.05` inside an `overflow: hidden` tile, and the label slides over the bottom of the image. On touch and without hover support the label stays below the image as today. (Tiles are not links, so there is no focus state to add.)
- [ ] **Step 2: Update README** as listed, in the README's existing style.
- [ ] **Step 3: Run the full check**: `mise x -- dart test` and `node --test test/` pass; `jaspr build` succeeds.
- [ ] **Step 4: Lighthouse** on `npx serve build/jaspr` for `/` and `/it/`, mobile and desktop (same command as `docs/lighthouse.md`). Expected: Performance 90+, the others 100, CLS 0. Record the numbers in `docs/lighthouse.md`. If Performance drops below 90, cut the per-letter `will-change` first.
- [ ] **Step 5: Screenshots** with Playwright at 1280 px and 390 px in both themes and both languages; confirm nothing is clipped or overlapping.
- [ ] **Step 6: Bump the version and commit** `chore: bump the version to 2.2.0`.
