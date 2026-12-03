# ADR-0035: The midnight theme: a navy night and a grass-green accent

- **Status:** Accepted
- **Date:** 2026-12-03
- **Related:** ADR-0030 (tokens and core components); `docs/design/README.md`; `apps/mobile/tool/svg/theme_colors.py`

## Context
The "Night match" look (green-black ground, amber accent) is the look of another app already on the market. The product owner compared, on the canvas page `theme2`, the same screens recoloured: first a new base (navy instead of green-black), then six accents on that base (mint, grass green, cyan, coral, lilac, fuchsia). They chose the navy base with the **grass-green** accent (2026-12-03). Only colours change: layout, fonts and components stay.

## Decision
- **New values, same token names**, except the accent: `NightMatchColors.amber` becomes `accent` (`#4ADE80`), `onAmber` becomes `onAccent` (`#052E16`), `AmberButton` becomes `AccentButton`. The rest keep their names: ground `#080D1C`, card `#0F1529`, raised `#161E36`, ink `#F2F5FB`, muted `#8F9AB6`, right `#2EF2A6`, wrong `#FF4D6A`, rival `#FFA24C` (orange: sky blue would fade into the navy), floodlight `#E6EEFF`.
- **RADAR's "close" tile is yellow** (`yellowCard`): with a green accent it would sit next to the green "right" tile. The Arabic rule text already said yellow; the English one now does too.
- **The canvas keeps drawing the old colours for now; one mapping turns them into the new ones.** `tool/svg/theme_colors.py` holds it: fixed pairs for the tokens, then rules by kind (grey-green dark → navy, grass → teal pitch, warm light → cool light, amber → green, sky → orange). Both world generators pass their SVG through it, so `--check` still compares against the canvas.
- **Game colours** (`findGameAccentColor`) keep their own hues; البازر takes the accent.

## Alternatives considered
- **Keep the green-black ground and change only the accent:** still reads as the other app.
- **Volt (lime on striped grass) and a light "day" theme:** shown on the canvas and rejected by the product owner.
- **Repaint every canvas artboard now:** 200+ files to recolour by hand while screens are still being drawn; the mapping gives the same result in the app and can be applied to the canvas later.

## Consequences
+ The app no longer looks like the other one; one file per side (Dart tokens, Python mapping) holds the theme.
+ Every golden was re-recorded in the same change, so later diffs show real changes only.
− The canvas and the app differ in colour until the canvas is recoloured; agents keep reading tokens by name, so a screen built from an amber artboard still comes out green.
− `right` (mint) and `accent` (green) are close; a screen that must tell "mine" from "correct" uses another cue (an icon, a label) or another colour, as RADAR does.
