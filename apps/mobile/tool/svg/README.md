# SVG pipeline

Icons and world art are plain SVG files in `apps/mobile/assets/`. `pubspec.yaml` runs each folder
through `vector_graphics_compiler` at build time (the `transformers:` entry), so the app ships a
compact binary and never parses SVG text. `flutter test` runs the same transformer.

```
canvas (.dc.html) ──extract_canvas_icons.py──▶ assets/icons/*.svg ──build──▶ AppIcon
Lucide (ISC)      ──add_lucide_icon.py───────▶ assets/icons/*.svg
```

## Using an icon

```dart
AppIcon(AppIcons.chevronStart, size: 20, color: NightMatchColors.ink)
```

- `AppIcons` (`lib/core/design/icons/app_icons.dart`) lists every file. The colour paints the whole
  icon, as `currentColor` does on the canvas; without `color` the ambient `IconTheme` decides.
- A directional icon (`isDirectional: true`: back chevron, send arrow) is drawn as the canvas draws
  it, for right-to-left, and mirrored in left-to-right.
- Never `Icons.*`: `test/architecture/material_icons_test.dart` fails the build. The files that
  still use it are in `test/architecture/material_icons_allowlist.dart`; delete your lines when you
  migrate.
- Need an icon that is not in the set? Ask in Sonnet's inbox: its name, where the canvas draws it.

## Adding an icon

1. **Drawn on the canvas** (preferred): from `apps/mobile` run `python3 -I tool/svg/extract_canvas_icons.py`.
   It prints name → artboards. A new icon shows as `unnamed-<hash>`: add `"<hash>": "<english-kebab-name>"`
   to `tool/svg/icon_names.json`, run it again, then add the name to `AppIcons`.
   `--check` fails when the files differ from the canvas (CI-friendly), `--strict` fails on an unnamed icon.
   The script keeps each icon as drawn (`viewBox` kept, `stroke="currentColor"`, no `aria-*`, no size),
   removes duplicates, and skips world drawings (width or height above 64, or full-bleed), board
   pieces with their own colours, and brand logos.
2. **Not on the canvas**: take it from Lucide: `npm pack lucide-static@<release at least two weeks old>`,
   unpack it into a new folder outside the repo, then
   `python3 -I tool/svg/add_lucide_icon.py <folder>/package/icons <lucide-name> [<our-name>]`.
   Record it in `assets/LICENSES.md`.
3. **Drawn for the app, not on the canvas**: write the SVG by hand in `assets/icons/`. The first line
   is `<!-- drawn by us, … -->` (the marker is `<!-- drawn `, the same idea as `<!-- lucide `).
   The extract script never overwrites or deletes that file. Record it in `assets/LICENSES.md`.
4. `AppIcons` needs one line; `test/core/design/icons/app_icons_test.dart` fails when the enum and
   the folder disagree. Run `fvm flutter test --update-goldens test/core/design/icons` and look at
   the gallery PNGs.

## What `flutter_svg` / `vector_graphics_compiler` do not support

An SVG that uses any of these is refused in review (TEAM-RULES §5):

- `<style>` blocks and CSS classes (use attributes), `<text>` and fonts, embedded raster `<image>`s;
- `filter` (blur, drop shadow, `feGaussianBlur`), `mask`, `<foreignObject>`, animation (`<animate>`);
- `currentColor` compiles to black (`--current-color`): `AppIcon` recolours the whole icon with a
  `ColorFilter`, so an icon must be one colour and use no opacity. A world SVG keeps its real colours.
- Gradients and clip paths work; blend modes do not.
- A quadratic curve (`Q`) in a translucent fill is drawn wrong (it bulges), and `opacity="0"` crashes the compiler.
  `svg_paths.py` rewrites every `Q` as a cubic (moved 0.2 px); `test/core/design/icons/svg_assets_test.dart` refuses
  `Q`, text, `rgba()` and opacity 0 in any shipped SVG.

## Checking one SVG

1. `dart run vector_graphics_compiler -i some.svg -o /tmp/some.vec` (from `apps/mobile`) prints
   warnings for anything it ignores.
2. Add it to the gallery test and look at `goldens/icon_gallery_*.png`, or for a world, at its golden
   next to the artboard.

## Worlds

`assets/worlds/<world>.svg` are the scenery of the game worlds, 390 × 844, written by
`python3 -I tool/svg/build_world_art.py` (`--check` fails when the files differ). The script holds the
geometry copied from each artboard; edit it, never the SVG. `worlds.md` lists, per world, what the file
holds and what the world engine must draw (glows, tint, lamps, players, per-mode colours) with the numbers.

```dart
Stack(children: [ColoredBox(color: WorldArts.minefield.baseColor), /* glows */ WorldArt(WorldArts.minefield), /* props, tint */])
```

`WorldArtCache.precacheAll(context)` decodes every world once at startup (the shell calls it); `WorldArt`
then paints on the first frame. Without it, a world appears a moment after its screen.

The six **tab worlds** (`stadium`, `trophy-room`, `tunnel`, `dugout`, `stands`, `locker`) are already one SVG
on the canvas, so `python3 -I tool/svg/build_tab_world_art.py [--check]` converts them: it
fills the `{{ }}` values, turns `rgba()` into colour + opacity and numbers into paths
(`oswald_digits.py`, made once by `extract_oswald_digits.py` from `Oswald-700.ttf`). One entry per world.

Compiler gotchas, all handled by the scripts and checked by `test/core/design/icons/svg_assets_test.dart`:

- `opacity="0"` crashes it (`Infinity or NaN toInt`): the scripts never write 0.
- A quadratic curve (`Q`) is drawn wrong when the path goes through its path-ops step (a translucent fill does):
  it bulges. `svg_paths.py` rewrites every `Q` as a cubic with its second control point moved 0.2 px.
- `rgba()` colours are avoided; the scripts write `#rrggbb` + `fill-opacity`.
- No text: an exported SVG has paths, never `<text>`.

## Why `vector_graphics` and not `SvgPicture.asset`

`SvgPicture.asset` parses the SVG text when the screen first draws, which shows as a flicker. A
compiled asset loads from bytes and can be precached (`vg.loadPicture`). `flutter_svg` stays in
`pubspec.yaml` because `vector_graphics_compiler` comes with it and it is the documented way to draw
a compiled asset (`SvgPicture(AssetBytesLoader(...))`); the app itself uses `VectorGraphic`.

## Pinned versions

`flutter_svg` is pinned to 2.3.0, `vector_graphics` to 1.2.3 and `vector_graphics_compiler` to 1.3.0:
the newer releases (flutter_svg 2.4+, compiler 1.3.7) need Dart 3.11 or 3.12, and our pinned Flutter
(`.fvmrc`, 3.38.5) ships Dart 3.10. Revisit the pins when `.fvmrc` moves, and keep each at least two
weeks old.
