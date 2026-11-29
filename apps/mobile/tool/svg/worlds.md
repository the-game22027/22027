# Worlds: what the SVG holds and what the engine draws

Each world file in `assets/worlds/` is the **scenery** of its artboard (`design/preview/project/<Name>.dc.html`),
redrawn by `tool/svg/build_world_art.py`, in the world's quiet look (the chalk-coloured, lowest-alpha mode).
Everything that depends on the game state belongs to the Flutter world engine (`lib/core/design/worlds/`),
which draws it **behind** the art (base colour, glows) or **above** it (tint, lamps, players).

Stack, back to front, for every world (this is the artboard's order):

1. `WorldArts.<world>.baseColor` fill;
2. the mode's glows (radial, `closest-side`, centre colour → transparent);
3. `WorldArt(WorldArts.<world>)` (the SVG: ambient blobs, lines, fixed props, bottom fade);
4. state props (lamps, players, seats, ball, trails…);
5. the mode's `tint`: a full-screen colour (`rgba(0,0,0,0)` when none).

Notes:

- The SVG already ends with the artboard's bottom fade (colour = base colour, solid under the cards).
  The artboard puts the tint under that fade; here the tint goes above it, which differs by a few percent only.
- Line colours in the SVG are fixed. A mode that recolours the lines (red in `boom`, amber in `open`)
  is approximated by the glow and the tint, or by drawing the same geometry again on top (given below).
- Numbers are `r,g,b,alpha`. Colours: amber `255,178,26`, blue `91,184,255`, red `240,68,58`, green `47,211,107`,
  chalk `238,243,234`, cream `255,242,209`.
- `WorldPresence.faint` (0.55) multiplies the whole stack during play; text sits on solid cards.
- Geometry is on the 390 × 844 artboard. `WorldArt` scales it to cover and pins it to the top; `DesignSpace`
  (x and sizes by width, y by height) does the same for painted layers, so they line up with the art.

## Pitch · `pitch.svg` · base `#07110C` · used by menus, rooms, results (ArenaHome, PlayHome, Squad, RoomLobby…)

- In the SVG: centre circle, halfway line and spot at alpha 0.10 (lights on), the bottom arc and box.
- Engine: glow ellipse `left -185, top -360, 760 × 620`, `255,242,209` 0.20 → 0.06 at 55% → 0 (× `glow` 1 on / 0 off);
  five lamps (6 px) at top 58, x 24 (left group) and 24 from the right, gap 4: on `#FFF5DB` + 8 px halo `255,237,178,0.9`,
  off `#3D4A42`; markings opacity 1 (on) / 0.3 (off). The Flutter `PitchWorld` already does this.
- Approximated: nothing; lights off is the engine dimming the SVG layer to 0.3 opacity.

## Studio · `studio.svg` · base `#060F0B` · البازر (Buzzer), OnboardBattle

- In the SVG: the top rule (y 40), the three rings (centre 195,554; r 200 / 160 / 120) and the LED dot grid
  (14 px, bottom 320 px, fading upwards) at the `play` alphas.
- Engine, per mode `tint` / haze / wall / led / ring: play `255,244,214` 0.09 / 0.05 / 0.10 / 0.06;
  buzz `255,178,26` 0.18 / 0.11 / 0.24 / 0.16; wrong `240,68,58` 0.14 / 0.08 / 0.18 / 0.12; win `47,211,107` 0.15 / 0.09 / 0.20 / 0.14.
  Canvas version 142 has **no beams**: the light is two soft hazes drawn with `paintRadialGlow` (the `wall` glow `left -80, right -80, top -160, h 560`
  and the `haze` glow `left -110, right -110, top -260, h 640`, colour `tint` at the mode's alpha) and seven lamps (10 px) at top 34, `space-around`,
  colour `min(1, haze × 5)`, halo 10 px `min(1, haze × 4)`. The Flutter `StudioWorld` does this in `fix/ui-no-beams`.
- Approximated: ring and LED colours of `buzz`, `wrong` and `win` (the SVG has the cream `play` look); the tint and the two hazes carry the mode.

## Minefield · `minefield.svg` · base `#07110C` · لغم (MINES)

- In the SVG: three soft blobs, the pitch (rect 18,108 354 × 680), the three radar rings (r 118, 176, 236, centre 195,410)
  and the four mine marks, at the `play` alphas (pitch 0.06, ring 0.07, mine 0.10).
- Engine, per mode `topGlow` / `centerGlow` / `tint`: bury `255,178,26,0.12` / `…,0.06` / none; play `…,0.08` / chalk 0.04 / none;
  rival `91,184,255,0.13` / `…,0.06` / none; scan `246,210,30,0.14` / `…,0.12` / `…,0.03`;
  boom `240,68,58,0.20` / `…,0.20` / `…,0.06`; win `47,211,107,0.20` / amber 0.14 / none.
  Glows: top `left -120, top -220, 630 × 520`; centre `left -90, top 220, 570 × 480`.
- Recolour per mode (draw again on top): pitch/ring/mines strokes (bury: ring amber 0.12, mines amber 0.22;
  rival: blue 0.14 / 0.16; scan: yellow 0.28 / 0.24; boom: red 0.26 / 0.34, pitch red 0.10; win: ring green 0.24, mines amber 0.28).
- Only in `boom`: the blast, a circle r 56 at 195,410 plus eight rays (`M195 326v20 M195 474v20 M111 410h20 M259 410h20 M136 351l14 14 M240 455l14 14 M254 351l-14 14 M150 455l-14 14`), red 0.38, width 2.
- Approximated: the pitch, ring and mine line colours of every mode but `play`.

## Vault · `vault.svg` · base `#0A120F` · الخزنة

- In the SVG: the dial (centre 195,300; face r 229; tick ring r 191–210, 48 ticks; inner ring r 190; eight bolts at r 205; two hinges at x -14, y 190 and 340), in steel `200,215,205,0.14`.
- Engine, per mode `steel` / `tick` / `glow` / `ray` / `tint`: play `200,215,205` 0.14 / 0.12 / 0.05 / none / none;
  locked `240,68,58` 0.40 / 0.22 / 0.10 / none / `…,0.05`; open `255,178,26` 0.55 / 0.30 / 0.22 / `255,214,120,0.10` / none.
  Glow `left -165, top -20, 720 × 640`. The canvas still draws conic **rays** in `open` (`left -45, top 60, 480 × 480`, 4° lit every 18°): a ray is refused by the no-beams rule (flagged to Opus); use a stronger glow instead.
- Approximated: steel, tick and bolt colours of `locked` (red) and `open` (amber); the SVG is the grey `play` look.

## Spotlight · `spotlight.svg` · base `#07110C` · المندس (IMPOSTER)

- In the SVG: the table (centre 195,470, r 120, fill `#0B1A12`), its dashed inner ring, the lamp pole and shade.
- Engine: a soft spot glow `420 × 420` (a radial haze, not a beam) centred on the focused seat; 4–8 seats of 30 px on a ring r 150 round 195,470 (the first at the bottom,
  `angle = π/2 + 2πi/count`), lit seat fill `light,0.85`, edge 2 px `light,1`, halo 24 px `light,0.6`, others `#0E1B14` with a chalk 0.16 edge;
  table edge `light,0.20` (the SVG draws it cream).
  Mode `light` / glow / tint: calm `255,242,209` 0.10 / none; clue amber 0.16 / none; vote red 0.12 / `…,0.03`; win green 0.20 / none; lose red 0.20 / `…,0.05`.
- Approximated: the table edge colour (the SVG draws it cream; the mode's light colour is `…,0.20`).

## AuctionHall · `auction-hall.svg` · base `#07110C` · المزاد

- In the SVG: the top ticker (y 108, with eight bars), the bottom ticker (y 742), the board grid and the podium, at the `pick` look. (The two converging accent lines of the old artboard are gone: no beams.)
- Engine, per mode `topGlow` / `stageGlow` / `tickerEdge` / `tickerBar` / `boardGrid` / `podium` / `tint`:
  bid amber 0.14 / amber 0.08 / amber 0.22 / amber 0.34 / chalk 0.06 / amber 0.18 / none;
  allin yellow `246,210,30` 0.26 / amber 0.20 / yellow 0.48 / yellow 0.58 / yellow 0.10 / yellow 0.38 / yellow 0.03;
  steal blue 0.20 / amber 0.14 / blue 0.36 / blue 0.44 / blue 0.08 / blue 0.26 / none;
  bust red 0.22 / red 0.14 / red 0.40 / red 0.48 / red 0.08 / red 0.26 / red 0.05;
  win green 0.22 / amber 0.18 / green 0.42 / amber 0.52 / chalk 0.08 / amber 0.34 / none;
  prove amber 0.12 / green 0.06 / amber 0.18 / amber 0.28 / chalk 0.05 / chalk 0.12 / none.
  Glows: top `left -120, top -180, 630 × 480`; stage `left -60, top 240, 510 × 420`. Ticker fill `255,178,26,0.05` in `bid` (the SVG has `14,27,20,0.45`).
- Approximated: ticker edge, bars, grid and podium colours of every mode but `pick` (the SVG is the grey `pick` look); the glows and the tint carry the mode.

## DressingRoom · `dressing-room.svg` · base `#07110C` · التشكيلة (LINEUP)

- In the SVG: the locker lines, the two benches, the bay pegs and an empty shirt in each of the 11 bays (6 on the top wall at y 196, x 32.5 + 65i; 5 below at y 466, x 39 + 78i).
- Engine: the owned shirts on top of the empty ones: mine fill amber 0.80 / edge amber 1 / glow `drop-shadow(0 0 10px amber 0.45)`; rival the same in blue. (`AppIcons.shirtSolid` is the same silhouette.)
  Glow `left -185, top -120, 760 × 640`. Mode `lines` / `glow` / `tint`: calm chalk 0.07 / cream 0.10 / none; play chalk 0.06 / cream 0.06 / none;
  wrong red 0.10 / red 0.14 / red 0.04; unmasked green 0.10 / green 0.16 / none; win green 0.12 / green 0.20 / none; lose red 0.10 / red 0.16 / red 0.04.
- Approximated: the locker-line colour of every mode but `play` (chalk 0.06).

## ForgedDesk · `forged-desk.svg` · base `#07110C` · مضروبة

- In the SVG: the faint pitch, the two tilted sheets (rotate -5° and 3.5° about 195,430) with their ruled lines, and the pen and lens at their `calm` alphas.
- Engine: glow 640 × 640 at (`left`, `top`) per mode; **not the desk lamp cone** `M300 0 L360 0 L390 300 L120 760 Z` that the canvas still draws: it is a cone, which the no-beams rule refuses (flagged to Opus). Use a small round glow at the lamp instead;
  pen `M372 604 → 292 700` + tip + two ink dots, amber, alpha `pen`; lens circle r 54 at 96,636 + handle, blue, alpha `lens`; the scan band (blue 0.09, 140 px, 4.5 s linear) in `investigate`;
  the stamp (Lalezar 70, rotated -12°, border 5).
  Mode (glow / glow at / lamp / lampOn / pen / lens / sheet edge): calm cream 0.05 / -125,110 / amber / 0.03 / 0.10 / 0.08 / chalk 0.08;
  forge amber 0.10 / -20,-120 / amber / 0.11 / 0.45 / 0.06 / amber 0.16; investigate blue 0.09 / -125,110 / blue / 0.03 / 0.06 / 0.40 / blue 0.16;
  found green 0.16 / -125,90 / green / 0.05 / 0.06 / 0.30; clean green 0.14; fooled red 0.15 / -125,90 / red / 0.05 / 0.30 / 0.06 / tint red 0.04.
- Approximated: sheet edge, pen, ink and lens alphas of every mode but `calm`.

## HexField · `hex-field.svg` · base `#07110C` · الهجمة

- In the SVG: the pitch (rect 16,92 358 × 700) and the 16-hex mesh at 0.055 / 0.07.
- Engine: glows `mainGlow` (`left -140, top 110, 670 × 580`), `westEastGlow` twice (`-90`/right `-90`, top 200, 220 × 340), `northSouthGlow` (`left 65, top 50, 260 × 180`);
  the attack vector `M22 330 L95 330 L135 265 L215 265 L255 330 L368 330` (amber, width 2.2, dash per mode) and the rival vector `M195 102 L195 196 L175 265 L215 334 L195 456` (blue, width 2, dash `5 9`);
  in `clear`, two dashed rings at 195,316 (r 78 amber 0.42, r 108 amber 0.18).
  Mode `mainGlow` / `westEast` / `northSouth` / `hexMesh` / attack / rival / dash / tint:
  calm amber 0.08 / amber 0.12 / blue 0.10 / chalk 0.07 / amber 0.34 / blue 0.26 / `7 7` / none;
  myPick amber 0.11 / amber 0.18 / blue 0.05 / amber 0.08 / amber 0.38 / blue 0.12 / `6 6` / none;
  rivalPick blue 0.11 / amber 0.05 / blue 0.18 / blue 0.08 / amber 0.12 / blue 0.38 / `8 8` / none;
  race amber 0.14 / amber 0.12 / blue 0.12 / chalk 0.08 / amber 0.28 / blue 0.28 / `2 6` / none;
  clear amber 0.18 / amber 0.22 / blue 0.10 / amber 0.11 / amber 0.52 / blue 0.18 / `3 5` / amber 0.03;
  locked red 0.16 / red 0.12 / blue 0.10 / red 0.08 / red 0.30 / blue 0.22 / `4 8` / red 0.05;
  claimedMe green 0.16 / amber 0.20 / blue 0.06 / green 0.09 / green 0.55 / blue 0.12 / solid / none;
  claimedRival blue 0.16 / amber 0.06 / blue 0.22 / blue 0.10 / amber 0.12 / blue 0.55 / solid / none;
  win green 0.22 / amber 0.26 / blue 0.04 / green 0.12 / amber 0.75 / blue 0.10 / solid / green 0.03;
  loss red 0.18 / amber 0.05 / blue 0.24 / blue 0.10 / amber 0.10 / blue 0.72 / solid / red 0.04.
- Approximated: the hex mesh colour of every mode but `calm` (chalk 0.07); the pitch lines are chalk 0.055 in every mode.

## HighPress · `high-press.svg` · base `#07110C` · الضغط العالي

- In the SVG: the pitch, five faint dashed rings (r 278, 226, 174, 122, 70 round 195,446) and the ball at the centre.
- Engine: glow `left -165, top 60, 720 × 720`; the `depth` active rings (1.5 px dashed, accent alpha `0.12 + 0.05 i`) and four pressers per active ring
  (12 px, accent alpha `0.30 + 0.12 i`, halo 3 px accent 0.08, at angle `2πk/4 + 0.5 i`); the ball edge `accent,0.9` and glow 24 px `accent,0.45`.
  Mode `accent` / lines / glow / tint: calm chalk / 0.07 / chalk 0.05 / none; myTurn amber / 0.07 / amber 0.10 / none; rivalTurn blue / 0.07 / blue 0.10 / none;
  prove `243,246,239` / 0.10 / 0.14 / none; win green / green 0.12 / green 0.20 / none; lose red / red 0.10 / red 0.16 / red 0.04.
- Approximated: the pitch line colour of `win` (green 0.12) and `lose` (red 0.10); the ball edge (chalk in the SVG).

## RallyPitch · `rally-pitch.svg` · base `#07110C` · وان تو (ONE_TWO)

- In the SVG: the pitch, the pass lane arc (`M300 520 C 250 470, 140 470, 90 520`, calm look) and the two players (24 px at 300,520 amber and 90,520 blue, edge 0.35).
- Engine: glow `left -150, top 140, 690 × 620`; the lane recoloured (accent 0.42, dash `8 8`, `2 6` while receiving); the trail (zigzag, one leg per return: x 268/112, y `410 - 46 i`, polyline accent 0.30 dash `3 7`, dots 10 px alpha `0.55 - 0.07 i`);
  active players edge 0.95 + halo 7 px 0.14; the ball 20 px (`#F3F6EF`, 3 px edge accent 0.9, glow 22 px accent 0.45) at me 290,478 / rival 80,478 / toMe 250,470 / toRival 120,470 / center 185,456 / out 185,610.
  Mode accent / glow / tint: calm white / chalk 0.05; iPass amber / 0.10; rivalPass blue / 0.10; iReceive amber / 0.14; rivalReceive blue / 0.14; returned green / 0.16; missed red / 0.16 / red 0.04; win green / 0.20.
- Approximated: the lane colour and dash, and the players' edges and halos of every mode but `calm`.

## SyncRadar · `sync-radar.svg` · base `#07110C` · توارد (SYNC)

- In the SVG: three rings (r 60, 120, 180 round 195,400) and the cross.
- Engine: glow `left -45, top 190, 480 × 480`; five seats (22 px, round 195,400 at r 120, the first at the bottom: `angle = π/2 + 2πi/5`), fill `#0E1B14`, edge 2.5 px (amber for me, blue for the others, 0.40);
  seats that locked or matched: fill tone 0.30, edge tone 0.95, halo 7 px tone 0.12; links between matching seats (a line for 2, a closed shape for 3+; width 2.6, amber 0.85 for mine, green 0.7 otherwise, amber 0.7 in `all`);
  two ping rings (280 px at 195,400, 1.5 px, accent 0.30, `sync-ping` 4.5 s, the second delayed 2.2 s) in `answering`.
  Mode accent / glow / tint: calm white / chalk 0.05; answering blue / 0.09; match green / 0.16; alone red / 0.12 / red 0.04; all amber / 0.18.
- Approximated: nothing; the lines are chalk 0.06 in every mode.

## TacticsBoard · `tactics-board.svg` · base `#0A1712` · إكس أو (GRID), the rock-paper-scissors turn

- In the SVG: the two soft blobs, the inset frame, the chalk marks (crosses, circles, dashed arrows, the goal) at `play` 0.07 and the four player dots at 0.35.
- Engine: only the alpha per mode: chalk `play` 0.07, `show` 0.16, `win` 0.10; the amber dots 0.35 / 0.70 / 0.90 (win) and the blue dots 0.35 / 0.70 / 0.35.
- Approximated: the chalk alpha of `show` (0.16) and `win` (0.10), and the dot alphas of `show`/`win`.

## ThreadLine · `thread-line.svg` · base `#07110C` · الخيط (THREAD)

- In the SVG: the five doors (outline only; centres 120,720 · 270,590 · 120,460 · 270,330 · 195,200; 56 × 72) and the thread in its unlit look
  (`chalk 0.08`, width 1.5, the last stretch dotted), plus the first stretch lit amber from the bottom.
- Engine: the lit segments (`thread,0.85`, width 3) for the rooms passed, the door the player is in (edge `243,246,239,0.55`, glow 22 px thread 0.35), the doors passed (edge thread), the door numbers (Oswald 700, 20 px),
  the two markers (18 px, amber me at the door's left −38, blue rival at its right +38; the end of the thread at 195,110).
  Mode `thread` / glow / tint: calm cream / cream 0.08; play amber / amber 0.06; wrong red / 0.14 / red 0.04; right green / 0.12; jump amber / 0.18; win green / 0.20; lose red / 0.16 / red 0.04.
  Glow `left -185, top 40, 760 × 760`.
- Approximated: the colour of the first lit stretch (amber in the SVG; the mode's thread colour otherwise).

## Tab worlds (complete drawings, `build_tab_world_art.py`)

Unlike the game worlds these files are the **whole** drawing of the artboard: their own sky, glows, lamp haze and props.
Put nothing behind them (`WorldArts.<world>.baseColor` is only the colour beyond the crop) and no glow on top.
The files are the `Full` presence. The engine fades a world with `WorldPresence`; the canvas's `Faint` values are
stadium / trophy room / tunnel / dugout opacity 0.45 (stadium's haze 0.6 of that), stands and locker 0.5.

| File | Artboard | Where | What the engine adds |
|---|---|---|---|
| `stadium.svg` | StadiumWorld | matches tab | nothing; the lamp haze and the two 110 px lamp glows (x 46 and 344, y 62) are in the file |
| `trophy-room.svg` | TrophyRoomWorld | ranking tab | nothing; the podium numbers 1, 2, 3 are paths (Oswald 700) |
| `tunnel.svg` | TunnelWorld | play tab | idle exit glow is 0.7; while searching, draw the exit again at 1 (`M150 330 Q195 300 240 330 L240 470 L150 470 Z`, cream, plus a 150 px glow at 195,400) |
| `dugout.svg` | DugoutWorld | squad tab | nothing |
| `stands.svg` | StandsWorld | network tab | nothing; you are the amber seat, friends the blue ones |
| `locker.svg` | LockerWorld | side menu | nothing; the shirt numbers (10, 7, 4, 23) are paths |

Each is one entry of `TAB_WORLDS` in the script; the canvas is the source, so a change there is one re-run.

## GridBoard

Not a world: it is the 3 × 3 board component (342 × 340). The Grid game's world is `TacticsBoard`.
