# Screen preview (design canvas source)

**This folder is the single source of truth for the app's screens.** Every agent and person edits the screens here, in git, and nowhere else.

The interactive preview at <https://claude.ai/artifact/8FEMWMkapvsvYy44orw8HD> is a published copy of this folder. Do not edit the canvas by hand. A Claude Code session publishes this folder to that link, because only Claude can write to a claude.ai artifact. If someone edits the canvas anyway, the next publish first pulls that edit back into this folder, so nothing is lost and the folder stays the source.

The Figma file is a copy too: `design/figma-plugin/` builds it. A screen changes here first, then in the plugin.

Copied from published version `1795642401-28f0` on 2026-11-25.

## What is here

- `project/canvas.json` is the index. It lists every artboard (`boards`: file name → position `x`, `y`, size `w`, `h`, `title`, `page`), the back-to-front `order`, the canvas `pages` (التطبيق, الماتش, إكس أو, البازر, الخزنة) and the sticky `notes`.
- `project/<Name>.dc.html` holds one artboard each: a phone screen (390 × 844) or a component (top bar, answer bar, board, game world).

## Rules for editing

1. **Change only what your task names.** Several agents work here. Do not reformat, rename or move files you were not asked to touch.
2. **Edit `canvas.json` only to add, remove, move or resize an artboard, or to change notes or pages.** Keep every other key exactly as it is, including `createdOnFiles`. A new artboard needs both a `boards` entry and a slot in `order`. Leave 80 px between frames in a row and 120 px between rows.
3. **Keep the artboard skeleton.** Each file is a whole HTML page:
   - keep `<script src="./support.js"></script>` in `<head>` exactly; the canvas provides that file;
   - all visible markup goes inside `<x-dc>`. Put fonts and `body{margin:0}` in `<helmet>`, styles inline in `style="…"`;
   - keep the `<script type="text/x-dc" data-dc-script data-props='…'>` block: classic JS, `class Component extends DCLogic`, with `renderVals()` returning the values used by `{{ name }}`;
   - `{{ … }}` is a lookup into `renderVals()`, never an expression;
   - repeats and branches are `<sc-for list="{{ items }}" as="item">` and `<sc-if value="{{ flag }}">`. Child components are `<dc-import name="BattleBar" game="البازر" …>`, with kebab-case props;
   - never build UI from script (`innerHTML`, `appendChild`). Close every element and quote every attribute;
   - no network except a Google Fonts `css2` link. No images by URL, no emoji icons: use inline stroke SVG;
   - links between screens are plain `<a href="OtherScreen.dc.html">`, which drives the prototype.
4. **Follow the design direction** in `docs/design/README.md`:
   - Arabic first and right to left (`dir="rtl"`); Egyptian Arabic copy;
   - Night match colors, with amber `#FFB21A` as the one accent;
   - me in amber on the right, the opponent in blue `#5BB8FF` on the left;
   - Western digits everywhere;
   - fonts: Lalezar (headlines), Readex Pro (UI), Oswald (digits);
   - every battle screen reuses `BattleBar` and `AnswerBar` and sits on its game's world, which is faint during play;
   - text on solid cards; touch targets at least 44 px.
5. **The server decides.** A screen never shows a result before the server would send it (CLAUDE.md §2.6).

## You cannot preview locally

The `.dc.html` files render only inside the canvas, because `support.js` comes from it. To see a change, ask the product owner to have a Claude Code session publish this folder.

## Publishing (Claude Code only)

1. Read the live canvas first. If its version is newer than the one above, merge the live changes into this folder. People also edit the canvas by hand.
2. Publish to the same URL with `root` = this folder: changed artboards as files, and `project/canvas.json` only if the index changed.
3. Update the version line above.
