# Build-time SVG compilation
> Icons and world art are plain SVG files that the build turns into a compact binary, so the app never parses SVG text.

**Problem:** `SvgPicture.asset` parses the XML the first time a screen draws it: a world pops in a frame late, and a heavy SVG costs real time on a cheap phone.

**How:**
- `pubspec.yaml` lists `assets/icons/` and `assets/worlds/` with `transformers: vector_graphics_compiler`. `flutter build` and `flutter test` both run it; the file keeps its name, the bytes become the compiled format.
- An icon is drawn with `VectorGraphic(loader: AssetBytesLoader(path))`, recoloured with a `ColorFilter` (the compiler paints `currentColor` black).
- `vg.loadPicture` returns a picture but keeps nothing, so `WorldArtCache` holds the decoded pictures at startup and `WorldArt` paints them with a `CustomPaint` on the first frame.
- Our SVGs come from scripts (`tool/svg/`), never by hand: the canvas is the source and a script rerun is a canvas update.

**In our code:** [tool/svg/README.md](../../apps/mobile/tool/svg/README.md), [app_icon.dart](../../apps/mobile/lib/core/design/icons/app_icon.dart), [world_art_cache.dart](../../apps/mobile/lib/core/design/icons/world_art_cache.dart), [svg_assets_test.dart](../../apps/mobile/test/core/design/icons/svg_assets_test.dart).

**Watch out:**
- The compiler has bugs: `opacity="0"` crashes it, and a quadratic curve (`Q`) in a translucent fill bulges. `svg_paths.py` and `svg_assets_test.dart` guard both; check a new SVG by looking at its golden.
- `flutter_svg` / `vector_graphics` versions must fit the Dart of the pinned Flutter (`.fvmrc`): the newest releases did not.

**Check yourself:** a world looks right in the golden test but flickers in the app. Why?
<details><summary>Answer</summary>The test waits for the async load before the picture is taken; the app draws the first frame before the load ends. Precache the world (`WorldArtCache.precacheAll`) so `WorldArt` has the picture on frame one.</details>
