# Sea redesign

## Why
The site is a 1:1 port of the old Flutter app. It works and scores 99-100 on Lighthouse, but it has no look of its own and opens with a life story instead of who Simone is. It is a personal home on the web (no single goal such as hiring), so it should feel personal and visual.

## Goals
- A distinct look: deep Mediterranean blue, sand text, one lemon accent (direction "B, Sea", chosen from three mockups).
- A hero that says who he is in one plain sentence, with a large name and portrait.
- Shorter, factual copy (EN and IT), written with the unslop rules.

## Non-goals
- No new framework, no new pages, no JavaScript beyond the existing theme script and birthday component.
- No change to content data structure or the YAML parity test.

## Constraints (all must still hold)
EN and IT pages; light/dark theme with no flash and the old `flutter.themeMode` key; birthday age and confetti; CV at `/assets/assets/pdfs/simone_pio_caronia_cv.pdf`; reduced-motion support; readable without JavaScript; Lighthouse mobile Performance 90+ and Accessibility/Best Practices/SEO 100; fonts stay Bebas Neue + Fira Sans Condensed (Latin subset); page weight stays small.

## Approaches
1. Restyle in place: new `web/styles.css`, reshaped hero in `lib/layout/portfolio_layout.dart`. Chosen: smallest change, keeps all verified behaviour.
2. Rebuild layout and components from scratch. Rejected: more risk, no gain for this design.

## Design (the builder's calls are marked)
- Dark: bg `#0c2b3b`, panel `#1d4a60`, text `#f3ecdc`. Light: bg `#f3ecdc`, text `#0c2b3b`. Accent `#f2c230` only for the CV button background, focus ring and small marks, always with dark text; never as text on sand. Final values to be tuned for WCAG AA contrast (builder's call).
- Hero: huge name left, one sentence, CV button, contact icons; portrait right with the two photos still cross-fading in a portrait frame; below it a strip of four hobby photo tiles.
- Below the hero: short intro, experience, education, projects, tech stack, certifications; remaining hobbies and soft skills as one quiet row each. Soft-skill emoji removed.
- Copy: intro rewritten shorter, naming places and years from the data. Shown to Simone in EN and IT before it is committed.
- Mobile: hero stacks (name, sentence, photo, tiles).

## Left to the builder
Exact spacing and type scale, which four hobbies fill the strip, tile crop, contrast tuning.
