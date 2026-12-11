# Licences of the art in `assets/`

Fonts keep their own OFL licence files in `fonts/` (the games' wordmark fonts in
`fonts/wordmarks/`: Latin-capital subsets served by the Google Fonts CSS API, all SIL OFL 1.1). Everything else is listed here.
Rule for any file added later (UI overhaul TEAM-RULES §5): CC0, MIT, ISC or Apache-2.0 only, with
the source URL, the author and the licence recorded below. Anything else is refused in review.

## `icons/` drawn by us (the design canvas)

Icons extracted from the inline SVGs of the canvas (`design/preview/project/*.dc.html`) by
`tool/svg/extract_canvas_icons.py`: the project's own work, no third-party licence. They are every
file in `icons/` that does not start with a `<!-- lucide` or `<!-- drawn` comment.

## `icons/` drawn by us for a screen (not on the canvas)

These four are original drawings for the match-level tiles. Each file starts with
`<!-- drawn by us, games UX pass -->`. The project's own work, no third-party licence.

- `level-mixed.svg` — a football with two crossing shuffle arrows
- `level-easy.svg` — a training cone
- `level-medium.svg` — a football boot with studs
- `level-hard.svg` — a football with flames

## `icons/` from Lucide (ISC)

- Source: <https://lucide.dev>, package `lucide-static` 1.71.0 (published 2026-11-10),
  <https://www.npmjs.com/package/lucide-static>.
- Author: Lucide Icons and Contributors. Licence: ISC. The licence text, with the notice for the
  few icons that Lucide derived from Feather (MIT, Cole Bemis), is `icons-lucide-LICENSE.txt`.
- Copied with `tool/svg/add_lucide_icon.py` (each file starts with a `<!-- lucide … -->` comment).

| File | Lucide name | Used instead of |
|---|---|---|
| `smartphone.svg` | `smartphone` | `Icons.phone_iphone`, `Icons.phone_android` |
| `user.svg` | `user` | `Icons.person_outline_rounded` |
| `log-out.svg` | `log-out` | `Icons.logout` |
| `minus.svg` | `minus` | `Icons.remove_rounded` |
| `plus.svg` | `plus` | `Icons.add_rounded` |
| `server.svg` | `server` | `Icons.dns_outlined` |
| `circle-alert.svg` | `circle-alert` | `Icons.error` |
| `circle-check.svg` | `circle-check` | `Icons.check_circle` |
| `info.svg` | `info` | the info icon on a game card (not drawn on the canvas yet) |
| `game-who-holds.svg` | `square-user` | the WHO_HOLDS (مين معاه؟) game icon in room setup and game guide |
| `swap.svg` | `arrow-left-right` (lucide-static 0.460.0) | the substitute button on a Bluff bench player |

## Competition logos (assets/leagues/, DEC-110)

These are trademarks of their owners, used in development only, to be cleared or replaced before a public release (DEC-110).

- `afcon.svg` — <https://commons.wikimedia.org/wiki/File:Coppa_Africa.svg> — Public domain
- `champions-league.svg` — <https://en.wikipedia.org/wiki/File:UEFA_Champions_League.svg> — PD
- `copa-america.svg` — <https://commons.wikimedia.org/wiki/File:Trofeo_de_Copa_America_Centenario.svg> — Public domain
- `egyptian-premier-league.svg` — <https://commons.wikimedia.org/wiki/File:Egyptian_Premier_League_logo_2026.svg> — Public domain
- `eredivisie.svg` — <https://commons.wikimedia.org/wiki/File:Eredivisie_nieuw_logo_2017-.svg> — Public domain
- `euro.svg` — <https://commons.wikimedia.org/wiki/File:UEFA_Euro_2028_Logo.svg> — Public domain
- `la-liga.svg` — <https://commons.wikimedia.org/wiki/File:LaLiga_EA_Sports_2023_Vertical_Logo.svg> — Public domain
- `world-cup.svg` — <https://commons.wikimedia.org/wiki/File:FIFA_World_Cup_Icon_%28Campionato_mondiale_di_calcio%29.svg> — Public domain
- `bundesliga.svg` — <https://en.wikipedia.org/wiki/File:Bundesliga_logo_(2017).svg> — non-free logo (en.wikipedia), development only
- `ligue-1.svg` — <https://commons.wikimedia.org/wiki/File:Logo_Ligue_1_McDonald%27s_2024.svg> — Public domain; sponsor name removed
- `premier-league.svg` — <https://en.wikipedia.org/wiki/File:Premier_League_Logo.svg> — non-free logo (en.wikipedia), development only
- `primeira-liga.svg` — <https://commons.wikimedia.org/wiki/File:Liga_Portugal_Betclic_logo.svg> — Public domain; sponsor name removed
- `saudi-pro-league.svg` — <https://commons.wikimedia.org/wiki/File:Saudi_Pro_League_Logo.svg> — Commons file, licence to check before release (DEC-110); CSS classes inlined as attributes
- `serie-a.svg` — <https://commons.wikimedia.org/wiki/File:Serie_A_logo_2022.svg> — Public domain; sponsor name removed
- `general.svg`, `national-teams.svg` — drawn by us (docs/design/games-ux-pass.md §3.1, §3.2)
