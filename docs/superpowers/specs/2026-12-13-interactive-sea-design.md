# Interactive Sea

## Why
The Sea redesign gave the site a look but almost no motion; the only animation is the portrait cross-fade. Simone wants it more interactive and catchy while staying minimal, so visitors remember it.

## Goals
- One memorable moment: water in the hero. The name reacts to the cursor like a ripple.
- A light "dive": the background deepens from sand toward deep blue as the page scrolls, and sections surface out of it.
- Small, purposeful responses elsewhere (portrait tilt, magnetic CV button, hobby tiles).

## Non-goals
- No new framework or library, no new pages, no change to content data or the YAML parity test.
- No entrance animation on every section or hover effect on every card.

## Anti-goals
A page that feels busy, slow, or like a template with effects bolted on.

## Constraints
Everything from the Sea spec still holds: EN and IT pages, light/dark theme with no flash, birthday and confetti, CV URL, readable without JavaScript, Lighthouse mobile Performance 90+ and the other three at 100, small page weight. New: the JS rule "nothing beyond theme script and Birthday" is lifted for one small vanilla script. All motion is off under `prefers-reduced-motion`; pointer effects are off on touch devices.

## Approaches
1. **Water in the hero (chosen), plus a light dive.** Most on-theme, one signature moment, everything else quiet.
2. Every element responds a little. Rejected: polished but no single moment, the common default.
3. Dive only. Rejected alone: too subtle to be catchy; kept as the light second layer.

## Design
- Load: name letters rise once, staggered (CSS, no JS needed). Then a cursor-following ripple on the name.
- Portrait tilts toward the pointer; the photo swap stays and cross-fades on hover.
- Hobby tiles lift and show their label on hover or focus; the CV button follows the pointer slightly.
- Scroll: background colour interpolates from the current theme's `--bg` toward a deeper blue; sections fade up once as they enter. Experience rows only highlight on hover.
- One vanilla script, `web/motion.js` (about 3 KB, deferred), progressive enhancement over the existing HTML and CSS.

## Left to the builder
Ripple technique (SVG displacement filter versus per-letter transforms; pick whichever holds 60 fps and stays within the Lighthouse limits), exact easing and timing, dive colours tuned for WCAG AA contrast in both themes, how the name is split into letters without hurting accessibility (keep the full name readable to screen readers).
