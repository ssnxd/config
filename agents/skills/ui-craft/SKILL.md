---
name: ui-craft
description: Required first step for any work a person will look at. Use it before you build, change, restyle or review a frontend screen, component, artifact, HTML page or report, email, PDF, slide deck, chart, dashboard or Remotion video, even for a one-line CSS or copy tweak. It loads the design skills in a fixed order and ends with the done gate (screenshots, slop detector, guidelines audit).
---

# UI craft

This skill sets the order. Each step's rules live in its own skill: load that skill with the Skill tool, apply it to the work, then go to the next step. Do not apply a step from memory.

## 1. Direction

Decide what the work must look like before you change it.

- Existing screen or project: keep its tokens and components. Read the repo's `DESIGN.md`, design-system docs and the screens next to yours. Never load `frontend-design` here: it pushes "distinctive" against the project's design.
- New surface with no tokens: load `frontend-design`. Before code, write down the subject, the audience and the page's job. Then write a token plan: 4 to 6 colours, type roles, layout, one signature element. Check the plan against the brief.
- Turn vague words into concrete changes before you act. "Bolder" must become "weight 600 on h2", not a guess.

## 2. The design skills, in this order

Load each one, in this order, for every change, however small. The order runs from structure to polish, so polish does not hide a structural fault. A small change still touches these areas: a hover state changes colour, contrast and focus parity, and a font tweak changes layout.

Steps 1 to 4 and 6 are never skipped. Steps 5, 7, 8 and 9 have one skip reason each, given on the step.

1. `better-layout`: grouping, alignment, reading order, responsive structure.
2. `better-typography`: type scale, spacing, wrapping, numerals.
3. `better-colors`: tokens, palettes, contrast.
4. `better-ui`: surfaces, radius, shadows, icons, optical alignment.
5. `better-writing`: labels, buttons, errors, empty states. Skip it only when the work has no interface copy.
6. `better-accessibility`: focus, names, ARIA, keyboard, zoom. For PDFs and decks: reading order, contrast, tagged headings.
7. `better-motion`: what moves and how. Skip it only when nothing moves.
8. `emil-design-eng`: interaction polish (press and hover states, popover origin, timing). Skip it only for static output: PDF, print, a static image.
9. `dataviz`: any chart, KPI tile, sparkline or table of figures. Skip it when there is no data.

Never skip a step because "the change does not touch it" or to save time. Load the skill, check the change against it, and write one line on what it found, even "no issue".

## 3. Notes by output type

| Output | Add |
| --- | --- |
| Frontend in a repo | Use the project's own components and idiom. Never bring in a new stack. |
| claude.ai artifact or local HTML | Pin the colour scheme to light and paint the page background. No dark-theme block unless asked. |
| PDF | Load `anthropic-skills:pdf` for the file work. Check page breaks, margins and that no line is cut off. |
| Slide deck | Load `anthropic-skills:pptx` for `.pptx`. One idea per slide. Check text overflow on every slide. |
| Email | Inline styles, table layout, width 600 px. Test in light mode. |
| Remotion video | Load `remotion-best-practices` before step 7 and follow its routing. |

House style for client work: no rounded or curved decorative boxes. Crisp, square, readable.

## 4. Build

- Build section by section. Look at each section before you start the next. Do not one-shot a whole page.
- Avoid the tells: Inter, purple or indigo gradients, gradient text, a centred hero over three feature cards, rounded cards with soft shadows, emoji icons. Also the "fixes" that became defaults: cream with serif and terracotta, near-black with one acid accent, broadsheet hairlines with zero radius. Also template chrome: ALL-CAPS eyebrow labels, pulsing status pills, nested cards, a thick accent bar down one side of a rounded box, "→" links, marketing filler.

## 5. Done gate

The work is not done until every item passes.

1. **Screenshots.** Open the page with `wombi` at each viewport it is designed for and screenshot each one (`wombi viewport <tab> <w>x<h>`):
   - Mobile only: `390x844`.
   - Desktop only, such as an admin tool: `1440x900`.
   - Responsive pages and web apps that run on both: both sizes.
   - Use the Figma frame's or the project's sizes when they differ.
   - PDF, deck or video: render every page, slide or key frame to PNG and look at each one.
2. **Compare.** Put each screenshot next to the reference: the Figma frame, the screen it must match, or the token plan. List the differences, fix them, screenshot again.
3. **Slop detector.** Run `DO_NOT_TRACK=1 npx impeccable@4.13.1 detect <changed files or dir>`. Exit 2 means findings. Fix each finding or say why it stays. A source scan runs pattern rules only, so for contrast and tiny text run it on the page URL too.
4. **Guidelines audit.** Load `web-design-guidelines` and run it on the changed files. It gives `file:line` findings. Ignore its "Title Case for headings/buttons" rule when the project uses sentence case.
5. **Motion.** Screenshots cannot show timing. Run `/review-animations` on the motion code. For jank, load `animation-performance`. Record the motion or ask Suraj to look.

## 6. Report

Put these in your report:

- The skills you loaded, in order, and each step you skipped with its reason.
- The screenshot paths.
- The detector result and the guidelines audit result.

No screenshot means not done.

After a session with design corrections, offer `/learn-taste` to turn them into rules in the repo's `DESIGN.md`.
