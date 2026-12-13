# Professional structure, dark first

## Why
After the cobalt and Manrope restyle the page still follows the old Flutter app's order: a hero with a portrait and four hobby photos, then intro, tech chips, soft skills, hobbies, projects, certifications, experience and education. Experience comes late, and the personal material comes first. Simone wants a more professional structure, further from the previous version, and darker colours. The audience is recruiters and clients (a reading Simone confirmed by approving the structure below).

## Goals
- Experience first after a short hero; a page a recruiter can scan in one pass.
- Dark by default, near-black navy, with cobalt primary and amber accent kept.
- Personal material (intro, soft skills, hobbies and their photos) at the end, in About.

## Non-goals
- No new framework, pages or content data; copy stays as it is, except one new nav label (Skills / Competenze).
- The motion layer (name ripple, portrait tilt, dive, reveals) and the birthday component stay.

## Anti-goals
Anything that still looks like the old two-column "title left, content right" rows, or a hero taller than one screen.

## Constraints
All earlier constraints hold: EN and IT pages, light theme still available through the toggle, no flash, `flutter.themeMode` fallback, birthday and confetti, CV URL, readable without JavaScript, reduced motion, print shows everything, key parity test, Lighthouse mobile Performance 90+ and 100 for the others, CLS 0, contrast 4.5:1.

## Approaches
1. **Re-order and re-skin the existing components** (chosen): the data components stay, the page order, markup wrappers, hero and CSS change. Smallest change that removes the old layout.
2. Rebuild every component from scratch. Rejected: same result for more risk.
3. Only recolour. Rejected: the user said the structure itself feels too close to the old version.

## Design
- **Order** (both languages, `content/index.md` and `content/it/index.md`): hero, Experience, Projects, Skills, Education, About, footer. Section ids: `experience`, `projects`, `skills`, `education`, `about`.
- **Top bar:** initials mark left; links Experience, Projects, Skills, About; right side language, theme, compact CV button. New key `ui.sections.skills` (Skills / Competenze).
- **Hero:** one screen at most, left aligned: the rippling name, role, one-line summary, contact icons. A small rounded portrait (two photos, tilt) on the right. The hobby strip is gone from here.
- **Experience** as a vertical timeline (line, amber dot, period, logo, role, company, bullets); Education uses the same item style, more compact.
- **Projects:** two-column card grid. **Skills:** tech stack and certifications as two labelled chip groups.
- **About:** intro, soft skills, hobbies with the photo tiles as a small gallery at the end.
- **Footer:** contact icons, CV link, "Created with Jaspr".
- **Colours (dark default; light via toggle):** dark `bg #0a0d14`, `panel #121826`, `fg #e8ecf5`, `muted #a9b3c9`, `mark #6c86ff`, `on-mark #0a0d14`, `accent #ffb020`, `deep #05070c`; light stays as today. With no saved choice the page is dark whatever the system setting is.

## Left to the builder
Exact spacing, bar behaviour on 320 px (nav row scroll, CV as icon), timeline details, which elements the reveals target after the wrappers change, final hex tuning for contrast.
