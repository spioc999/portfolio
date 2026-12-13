# Lighthouse results

Lighthouse 12.8.2, `--only-categories=performance,seo,accessibility`, one run per
preset. Desktop uses `--preset=desktop`.

## Baseline: live Flutter site (2026-12-13)

URL: `https://spioc999.github.io/` (v1.5.1)

| | Performance | SEO | Accessibility | FCP | Speed Index | CLS | Transfer size |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Mobile | not scored (NO_LCP) | 100 | 86 | 1.4 s | 5.9 s | 0 | 8,725 KiB |
| Desktop | not scored (NO_LCP) | 100 | 86 | 0.3 s | 1.1 s | 0 | 8,726 KiB |

Notes:

*   **Performance has no score.** Lighthouse could not find a Largest
    Contentful Paint, because the Flutter canvas contains no text or image
    element in the page. LCP and Total Blocking Time are empty, so the
    category score cannot be computed.
*   **SEO is already 100.** The Lighthouse SEO audit only checks the title,
    description, viewport and crawlability. It does not check whether the page
    has any content, so it does not capture the real problem (no text in the
    HTML, Italian not indexable).
*   **Accessibility 86** fails: `html-has-lang`, `meta-viewport`.
*   The page transfers about 8.7 MB.

## Go/no-go: `jaspr build` output served locally (2026-12-13)

`npx serve build/jaspr` (compresses like GitHub Pages), Lighthouse 12.8.2, one
run per row. The Python `http.server` sends files uncompressed and gave
misleading numbers (mobile 71), so it is not used.

| Page | Preset | Performance | Accessibility | Best Practices | SEO | FCP | LCP | TBT | CLS | Transfer |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `/` | Mobile | 97 | 100 | 100 | 100 | 1.2 s | 2.5 s | 0 ms | 0 | 281 KiB |
| `/it/` | Mobile | 97 | 100 | 100 | 100 | 1.2 s | 2.5 s | 0 ms | 0.001 | 281 KiB |
| `/` | Desktop | 100 | 100 | 100 | 100 | 0.3 s | 0.5 s | 0 ms | 0 | 285 KiB |
| `/it/` | Desktop | 100 | 100 | 100 | 100 | 0.3 s | 0.5 s | 0 ms | 0 | 285 KiB |

G3 is met with the Jaspr `Birthday` component in place (G9 stays as is).

How the first run (mobile 76) was fixed:

*   The three Fira Sans WOFF2 files were 140 KB each (Cyrillic, Greek and other
    scripts). They are now subset to Latin and Latin-1 with `pyftsubset`
    (about 19 KB each; Bebas Neue 11.5 KB). That is the main gain.
*   The two hero photos went from 800 px to 560 px wide (24 KB and 19 KB). The
    first has `fetchpriority="high"`, the second is `lazy` and `low`.
*   Hobby photos went from 400 px to 320 px wide.

## After cutover: live site

Not yet recorded.

## After the Sea redesign (local, `npx serve`, Lighthouse 12)

| Page | Form factor | Performance | Accessibility | Best Practices | SEO | CLS | LCP |
|---|---|---|---|---|---|---|---|
| `/` | mobile | 98 | 100 | 100 | 100 | 0.002 | 2.4 s |
| `/it/` | mobile | 98 | 100 | 100 | 100 | 0.002 | 2.4 s |
| `/` | desktop | 100 | 100 | 100 | 100 | 0.016 | 0.5 s |
| `/it/` | desktop | 100 | 100 | 100 | 100 | 0 | 0.5 s |

## After the interactive refactor (local, `npx serve`, Lighthouse 12.8.2)

`web/motion.js` added (about 6 KB unminified, deferred); per-letter hero name, dive background, reveals.

| Page | Form factor | Performance | Accessibility | Best Practices | SEO | CLS | LCP | TBT |
|---|---|---|---|---|---|---|---|---|
| `/` | mobile | 98 | 100 | 100 | 100 | 0 | 2.3 s | 0 ms |
| `/it/` | mobile | 98 | 100 | 100 | 100 | 0 | 2.3 s | 0 ms |
| `/` | desktop | 100 | 100 | 100 | 100 | 0 | 0.5 s | 0 ms |
| `/it/` | desktop | 100 | 100 | 100 | 100 | 0 | 0.5 s | 0 ms |

## After the cobalt and Manrope restyle (local, `npx serve`, Lighthouse 12.8.2)

One variable Manrope WOFF2 (24 KB, Latin) replaces Bebas Neue and the three Fira Sans files.

| Page | Form factor | Performance | Accessibility | Best Practices | SEO | CLS | LCP | TBT |
|---|---|---|---|---|---|---|---|---|
| `/` | mobile | 99 | 100 | 100 | 100 | 0 | 2.0 s | 0 ms |
| `/it/` | mobile | 99 | 100 | 100 | 100 | 0 | 2.0 s | 0 ms |
| `/` | desktop | 100 | 100 | 100 | 100 | 0 | 0.5 s | 0 ms |
| `/it/` | desktop | 100 | 100 | 100 | 100 | 0 | 0.5 s | 0 ms |

## After the professional structure (local, `npx serve`, Lighthouse 12.8.2)

Experience-first order, new bar and hero, timeline, dark by default.

| Page | Form factor | Performance | Accessibility | Best Practices | SEO | CLS | LCP | TBT |
|---|---|---|---|---|---|---|---|---|
| `/` | mobile | 99 | 100 | 100 | 100 | 0 | 2.0 s | 0 ms |
| `/it/` | mobile | 99 | 100 | 100 | 100 | 0 | 2.0 s | 0 ms |
| `/` | desktop | 100 | 100 | 100 | 100 | 0 | 0.5 s | 0 ms |
| `/it/` | desktop | 100 | 100 | 100 | 100 | 0 | 0.5 s | 0 ms |

The first run scored Accessibility 98 (`heading-order`: project cards were `h4` under an `h2`); they are `h3` now.
