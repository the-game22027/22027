# Licences of the art in `assets/`

Fonts keep their own OFL licence files in `fonts/` (the games' wordmark fonts in
`fonts/wordmarks/`: Latin-capital subsets served by the Google Fonts CSS API, all SIL OFL 1.1). Everything else is listed here.
Rule for any file added later (UI overhaul TEAM-RULES §5): CC0, MIT, ISC or Apache-2.0 only, with
the source URL, the author and the licence recorded below. Anything else is refused in review.

## `icons/` drawn by us (the design canvas)

Icons extracted from the inline SVGs of the canvas (`design/preview/project/*.dc.html`) by
`tool/svg/extract_canvas_icons.py`: the project's own work, no third-party licence. They are every
file in `icons/` that does not start with a `<!-- lucide` comment.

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
