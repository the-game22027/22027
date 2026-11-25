# Sound and haptics

What every moment of the app sounds and feels like. Goal: a match you can **feel** without reading the screen, and a game people want to open every day (product owner, 2026-11-25).

## Rules

1. **Feedback, never information.** Everything a sound or vibration says is also on screen. A muted phone loses nothing but delight.
2. **The server decides, the sound follows.** A tap gets an instant press feel (light haptic, click) locally. Anything that tells a result (right, wrong, buzz won, cell taken) plays only when the server event arrives (`round:buzzed`, `round:wrong`, `grid:claimed`, `round:result`…). Never a "correct" sound before the server says so (CLAUDE.md §2.6).
3. **Short.** Most sounds under 400 ms; only match end and segment wins may run to ~1.5 s. A sound never covers the next event.
4. **One sonic world, two venues.** The app and the arena sound like a stadium (whistle, crowd, floodlights); each game adds its own layer: البازر = TV studio (buzzer, blips), إكس أو = chalk on a board.
5. **Respect the phone.** iOS: the ambient audio session, so the silent switch mutes sounds and other apps' music keeps playing. Android: media volume. Haptics follow the system setting. حسابي gets two switches: الأصوات, الاهتزاز (both on by default).

## Haptics vocabulary (Flutter `HapticFeedback`, no extra package)

| Name | Call | Meaning |
|---|---|---|
| tick | `selectionClick()` | a choice moved: chip, day, team, RPS pick, cell picked |
| tap | `lightImpact()` | a button pressed (before the server answers) |
| thud | `mediumImpact()` | something happened to me: my turn, a cell taken |
| slam | `heavyImpact()` | a big moment: buzz won, match found |
| yes | `mediumImpact()`, 90 ms, `lightImpact()` | right answer, round won (rising) |
| no | `heavyImpact()`, 120 ms, `heavyImpact()` | wrong answer, buzz taken by the other player |

## Moments

### App

| Moment | Trigger | Sound | Haptic |
|---|---|---|---|
| Splash: floodlights on | splash frame 2 | stadium lights "clunk", low crowd hum fading in | slam |
| Sign-in succeeded | session stored | short whistle | yes |
| Prediction saved | `PUT` prediction 200 | soft pencil click | tick |
| Prediction locked at kickoff | `locked: true` | — | — |
| Man of the Match vote | vote accepted | crowd "ooh" (short) | tick |
| Enter battle mode | tap الملعب | tunnel footsteps → lights clunk (0.6 s, matches the animation) | slam |
| Leave battle mode | tap خروج | lights dim (soft) | tap |

### Every battle

| Moment | Trigger | Sound | Haptic |
|---|---|---|---|
| Opponent found | `battle:found` | referee whistle + crowd swell | slam |
| Ready | `battle:ready` ack | click | tap |
| Next game intro | `segment:start` | crowd swell, game's own sting (studio / chalk) | thud |
| Last 3 seconds of a timer | server deadline − 3 s, each second | clock tick, higher on the last | tap each |
| Segment won / lost | `segment:end` | short crowd cheer / short "aww" | yes / — |
| Match won | `battle:completed`, `outcome: WIN` | full crowd roar, final whistle (1.5 s) | yes, then slam |
| Match lost / draw | same, `LOSS` / `DRAW` | final whistle, soft crowd | thud |
| Opponent left | `endReason: FORFEIT` | whistle | thud |

### البازر (TV studio)

| Moment | Trigger | Sound | Haptic |
|---|---|---|---|
| A piece of the question appears | `round:clue` | soft blip, one step higher per piece (tension rises) | — |
| I press بازر | tap | button press | tap |
| I got the buzz | `round:buzzed`, me | the big buzzer | slam |
| Too late | ack `BUZZ_TAKEN` | dull thud | no |
| Opponent got the buzz | `round:buzzed`, them | their buzzer, lower pitch | thud |
| Wrong answer (anyone) | `round:wrong` | referee whistle, short | no (only for me) |
| Right answer | `round:result`, winner me | studio "ding" + crowd cheer | yes |
| Nobody got it | `round:result`, no winner | descending blips | — |

### إكس أو (chalk board)

| Moment | Trigger | Sound | Haptic |
|---|---|---|---|
| Rock-paper-scissors pick | tap | chalk tap | tick |
| Rock-paper-scissors reveal | `battle:rps-result` | drum hit; whistle if I start | thud |
| My turn | `grid:turn`, me | soft chime | thud |
| I pick a cell | tap | chalk tap | tick |
| A cell is mine | `grid:claimed`, me | chalk stroke (an X drawn) | thud |
| Opponent takes a cell | `grid:claimed`, them | chalk stroke, lower | tap |
| Wrong try | `grid:missed` | referee whistle | no (only for me) |
| Three in a row | `round:result`, line | three rising chalk strokes + crowd | yes |
| Draw | `round:result`, no line | eraser swipe | — |

## Assets (zero budget)

- **About 20 short sounds**, from CC0 sources only (Kenney audio packs, freesound.org with the CC0 filter) or recorded ourselves (chalk, pencil, clicks are easy to record). Keep the source and licence of each file next to it (`assets/sounds/LICENSES.md`), checked before release.
- Short `.ogg` (Android) and `.m4a` (iOS) files, normalized to the same loudness, preloaded when battle mode opens so the first buzz never lags.
- No music at launch.

## Open (product owner)

- A quiet crowd ambience under every battle: on by default, off, or a third switch?
- Commentator voice lines ("جووووول!") for big moments: fun and very Egyptian, but each line needs a voice and recording. Later?
