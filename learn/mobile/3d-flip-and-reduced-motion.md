# 3D card flip with reduced-motion fallback
> A 3D tile flip uses `Transform` with a perspective `Matrix4` and `rotateY`, swaps faces at 90 degrees, mirrors the front face so text stays readable, and cross-fades when reduced motion is on.

**Problem:** a naive `rotateY(0 → π)` draws the front face backwards like a mirror once it passes 90°, looks flat without perspective, and makes motion-sensitive players sick if it ignores OS accessibility settings.

**How:**
- **Perspective matrix:** `Matrix4.identity()..setEntry(3, 2, 0.0018)..rotateY(angle)` adds depth along the Z axis as the tile turns from `0` to `π`.
- **Swap at `π / 2`:** below 90° render the face-down back; at or above 90° render the revealed front wrapped in `Matrix4.rotationY(math.pi)` so the text flips right-side-up again.
- **Animate only on real changes:** drive an `AnimationController` (~350 ms) inside `didUpdateWidget` when `isOpen` changes, starting at `value: isOpen ? 1 : 0` so already-open tiles after a resync do not replay their flip.
- **Reduced motion:** check `MediaQuery.disableAnimationsOf(context)`; when true, render an `AnimatedSwitcher` cross-fade instead of the 3D turn.

**In our code:** `MeenTile` in [meen_tile.dart](../../apps/mobile/lib/features/battles/games/who_holds/presentation/widgets/meen_tile.dart) and its reduced-motion widget test in [who_holds_widget_test.dart](../../apps/mobile/test/features/battles/games/who_holds/presentation/who_holds_widget_test.dart).

**Watch out:** `Transform` rotates visually around `Alignment.center` without changing layout size; keep both faces the same fixed height so the 7-tile row never jumps mid-flip.

**Check yourself:** why wrap the revealed face in an extra `Matrix4.rotationY(math.pi)` after `angle >= math.pi / 2`?
<details><summary>Answer</summary>Rotating a widget past 90° around the Y axis views it from behind, which horizontally mirrors its text. Adding a second 180° rotation cancels the mirror so the revealed value reads normally.</details>
