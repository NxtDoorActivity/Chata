# Design System

Calm, premium, professional, spacious. One clear purpose per screen. Code: `lib/core/theme/`, `lib/core/widgets/`.

## Brand palette

| Name | Hex | Use |
|---|---|---|
| Midnight Navy | #102A43 | Logo field, light-mode text, dark-mode surface |
| Medical Teal | #148C80 | Brand accent, icons, large elements |
| Soft Mint | #9EDCD0 | Dark-mode selection, "assessed, no abnormal finding" |
| Cream Gold | #E5D4B8 | Logo lettering, dark-mode brand accent |
| Clinical White | #FFFFFF | Light-mode surfaces |
| Cool Gray | #F4F7F9 | Light-mode background, dark-mode text |

Added for accessibility: `tealStrong` #0F766C (light-mode filled controls and teal text; DECISIONS D-007), `navyDeep` #0B1E30 (dark background), `navyRaised` #183A5A (dark elevated surface).

## Semantic tokens (`MvpTokens`)

`textPrimary`, `textSecondary`, `background`, `surface`, `surfaceElevated`, `border`, `success`, `warning`, `error`, `selection`, `onSelection`, `brandAccent`, and clinical finding tokens. Widgets read them with `context.tokens`. `test/unit/theme_contrast_test.dart` enforces WCAG AA 4.5:1 for every text token on both backgrounds in both themes, and 3:1 for the non-text "not assessed" marker.

## Clinical finding colours (spec §18.5)

| Finding | Light | Dark | Icon |
|---|---|---|---|
| Point tenderness | red #B42318 | #FDA29B | `adjust` |
| Diffuse tenderness | orange #C4320A | #F79009 | `blur_on` |
| Altered sensation | blue #1D4ED8 | #93C5FD | `grain` |
| Assessed, normal | teal/mint | #9EDCD0 | `check_circle_outline` |
| Not assessed | neutral #627D98 | #9AA9B8 | `radio_button_unchecked` |

Every finding also shows a text label. Colour is never the only signal (§32); exercise results use icons and words as well.

## Typography

- Headings (`displaySmall` … `titleLarge`) and the logo placeholder: **Source Serif 4**, Regular (400), bundled in `assets/fonts/source_serif_4/` (Adobe release 4.5.1, unmodified static TTFs: Regular, Italic, Semibold, Bold). Licence: SIL Open Font License 1.1 (`OFL.txt` alongside), which permits bundling in a commercial app; the files must not be modified or renamed under the reserved name "Source". Source Serif 4 has no CJK glyphs, so Japanese and Chinese headings fall back through `Georgia, Noto Serif, Times New Roman, serif` to the platform's CJK serif.
- Body, navigation, questions, documentation: platform sans-serif (SF Pro / Roboto). A bundled body font (e.g. Inter) is still open (DECISIONS Q-05).
- All sizes come from the Material type scale so they follow system text scaling.

## Logo

`MvpWordmark` is a **text stand-in** built from the spec description (serif, oversized V, smaller M and P, cream gold on navy, flat, no ornaments). The approved logo file was not in the repository. Replace the stand-in with the approved vector asset in `assets/brand/` without altering the mark (§7). `MvpLogoTile` places the mark on its navy field.

## Components

- Cards: 16 px radius, 1 px border, no elevation.
- Buttons: 52 px minimum height, 14 px radius. Filled for the single primary action per screen.
- `StatusPill`: outlined, warning colour, icon + text. Marks demo content and features in development.
- `SectionHeader`: serif title with header semantics.
- `EmptyState`: icon, title, message. Used instead of placeholder data.
- `ContentWidth`: caps reading width at 720 dp (560 dp for onboarding) on tablets.

## Layout

Phones: bottom navigation bar. Width ≥ 600 dp: navigation rail. Spacing on an 4 dp grid (common values 8, 12, 16, 20, 24, 28).

## Motion

Material defaults only, which honour the platform reduce-motion setting. No decorative animation.

## Open items

Approved dashboard renders were not in the repository; the dashboard follows the written spec (§9) and should be compared against the renders when supplied.
