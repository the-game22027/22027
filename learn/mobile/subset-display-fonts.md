# Subset display fonts
> A font used for a few logo words only needs those letters in the file.

**Problem:** sixteen full logo fonts would add megabytes to the app for sixteen words.
**How:**
- Ask for only the needed characters (the Google Fonts CSS API takes `&text=`).
- Bundle the files; never fetch fonts at run time.
- Keep each font's licence next to it (all SIL OFL here).
- Load the same files in `flutter_test_config.dart`, or goldens draw boxes.

**In our code:** [game_brand.dart](../../apps/mobile/lib/core/design/games/game_brand.dart), [flutter_test_config.dart](../../apps/mobile/test/flutter_test_config.dart), [LICENSES.md](../../apps/mobile/assets/LICENSES.md).
**Watch out:** a new wordmark with a letter outside the subset (lower case, Arabic) silently falls back to another font.
**Check yourself:** why can't these subsets write the Arabic name?

<details><summary>Answer</summary>They hold only Latin capitals, digits and a few marks, so the Arabic name uses the UI font.</details>
