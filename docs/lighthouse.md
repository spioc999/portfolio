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

## Go/no-go: `jaspr build` output served locally

Not yet recorded.

## After cutover: live site

Not yet recorded.
