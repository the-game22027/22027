import 'package:flutter/widgets.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// The decoded world scenery, kept in memory for the life of the app. [precacheAll] fills it once
/// at startup (the shell calls it), so [WorldArt] paints a world on the very first frame instead
/// of loading it after the screen is already showing.
class WorldArtCache {
  const WorldArtCache._();

  static final _pictures = <WorldArts, PictureInfo>{};

  /// The decoded picture, or null before [precacheAll] reached it.
  static PictureInfo? pictureOf(WorldArts art) => _pictures[art];

  /// Loads every world. [context] must sit under the app's `Directionality` and `Localizations`.
  static Future<void> precacheAll(BuildContext context) => Future.wait([
    for (final art in WorldArts.values)
      if (!_pictures.containsKey(art)) _precache(art, context),
  ]);

  static Future<void> _precache(WorldArts art, BuildContext context) async {
    _pictures[art] = await vg.loadPicture(
      AssetBytesLoader(art.assetPath),
      context,
    );
  }

  /// Forgets every picture; for tests that must start cold.
  static void clearForTests() {
    for (final info in _pictures.values) {
      info.picture.dispose();
    }
    _pictures.clear();
  }
}
