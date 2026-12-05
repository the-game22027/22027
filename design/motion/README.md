# Game intros: the base every game follows

Product owner, 2026-12-04. Each battle game opens with a 2-second sting before its first round. The sting is made in Rive from the source in this folder (`rive` CLI 1.12+), exported as a `.riv`, and played by the app.

## The idea: the letters play the game

No hands, no props, no illustrations. **The game's name is the hero, and its letters do the game's mechanic.** BUZZ letters buzz and fire. VAULT letters turn like a combination dial and click shut. TRAP drops a letter through the floor. Anyone who sees the sting once knows what the game is about before reading a rule.

## The four beats (120 frames at 60 fps = 2.0 s)

| Beat | Frames | What happens |
|---|---|---|
| 1. Dark | 0–10 | The game's world is black. One small signal in the accent colour (a light, a dot, a line). |
| 2. Arrival | 10–32 | The letters arrive one by one, fast, each landing with weight. |
| 3. Signature | 32–90 | The letters perform the mechanic. One peak moment, with a flash or ring in the accent colour. |
| 4. Hand-off | 90–120 | The hook line fades in under the name, then the name rises and shrinks to the battle bar's title slot (y 96, scale 0.32), where the battle screen takes over. |

## Rules

- **Type:** the game's Latin wordmark face (see the names page), uppercase. The hook line is Readex Pro, Arabic, 18 px, muted.
- **Colour:** the night match ground `#07110C`, one accent per game, white `#F3F6EF` only for flashes. Nothing else.
- **Easing tokens** (cubic `x1 y1 x2 y2`):
  - `snap` = `0.2 0 0 1`: every arrival and every release.
  - `windup` = `0.6 0 0.9 0.4`: the short pull back before the peak.
  - `settle` = elastic, amplitude 1, period 0.35: the landing after the peak, once per sting.
- **One peak.** Exactly one moment per sting gets the flash or ring. Everything else stays quiet.
- **Artboard:** 390 × 844, the phone screen; the name centred at y 400.
- **State machine** `Intro`: plays once on load. The trigger input `skip` jumps to the last frame (the app allows a skip after 0.6 s).
- **Reduced motion:** the app shows the last frame with a 300 ms fade and never plays the `.riv`.
- **The server decides when the round starts.** The sting is decoration: the app plays it while it waits for `round:start`, and cuts it if the round starts first.

## Signature per game

| Game | The letters… |
|---|---|
| BUZZ | buzz in place, then fire: the word punches forward with one amber ring. |
| MYSTERY | arrive masked as blocks and unmask one by one, the last one last. |
| GRID | drop into a 3 × 3 grid and a line strikes through a row. |
| TRAP | one letter steps on a mine and falls through the floor, then pops back. |
| ALL IN | slide in from the edges and stack into the middle like chips pushed in. |
| VAULT | spin like a combination dial and click into place, one per digit. |
| HEX | hop across hexagon cells to the far side. |
| FAKE XI | stand as eleven dots in a formation; one turns red and becomes the word. |
| ONE-TWO | pass the word back and forth in two halves. |
| THREAD | a single line threads through every letter and pulls them into line. |
| SUS | every letter leans away from one letter, which shakes. |
| PRESS | get squeezed from both sides until they hold. |
| RADAR | appear only where the sweep passes. |
| SOLO | wait in the dark until one spotlight finds them. |
| BRIDGE | an arch grows from the first letter to the last. |
| UNDERCOVER | arrive face down as cards and flip one by one. |

## Folder

- `fonts/`: the font files (Google Fonts, OFL).
- `<game>/`: one Rive project per game (`rive.yaml`, `scene.rml`). Preview with `rive design/motion/<game>`, check with `rive design/motion/<game> --verify` and `rive inspect design/motion/<game> --summary`.
