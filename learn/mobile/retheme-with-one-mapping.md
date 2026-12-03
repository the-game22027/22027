# Retheme with one mapping
> When the colours change but the shapes do not, write the old-to-new mapping once and run every output through it.

**Problem:** the midnight theme (ADR-0035) changed every colour, while the canvas still draws the old ones. Recolouring 200 artboards and 20 world SVGs by hand, then keeping them in step with the Dart tokens, means three copies of the theme and drift on the first edit.

**How:**
- The tokens keep their names, so 200 screens change with one file: `night_match_colors.dart`. Only a name that described a look (`amber`) was renamed to its job (`accent`).
- One Python function maps an old colour to a new one: fixed pairs for the known tokens, then rules by kind (dark grey-green → navy, warm light → cool light, amber → green). The world generators run their SVG through it before writing, so the canvas stays the geometry source and `--check` still works.
- Every golden is re-recorded in the same commit, so the next diff shows only real changes.
- Look for meaning carried by colour alone: RADAR's "close" was amber next to a green "right"; with a green accent it needed yellow.

**In our code:** [theme_colors.py](../../apps/mobile/tool/svg/theme_colors.py), [night_match_colors.dart](../../apps/mobile/lib/core/design/night_match_colors.dart), [radar_tile_cell.dart](../../apps/mobile/lib/features/battles/games/radar/presentation/widgets/radar_tile_cell.dart).

**Watch out:** colours that are data, not theme (a club's colour, a competition's crest) must pass through untouched. Rules by hue would repaint Liverpool's red.

**Check yourself:** why name the token `accent` and not `green`?
<details><summary>Answer</summary>The next theme change would leave a token called `green` holding another colour. A name after the job (`accent`, `rival`, `muted`) survives any palette.</details>
