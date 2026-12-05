import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/design/games/art/art_pen.dart';
import 'package:the_game/core/design/games/art/game_scenes.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';

import 'bounds_canvas.dart';

void main() {
  // One pixel of room for anti-aliasing and round caps.
  final allowedZone = ArtPen.safeZone.inflate(1);

  for (final gameType in playableGameTypes) {
    test('the ${gameType.name} scene keeps its parts inside the safe zone', () {
      final scene = findSceneOfGame(gameType);
      expect(scene, isNotNull);
      for (var step = 0; step < 20; step++) {
        final canvas = BoundsCanvas();
        scene!(ArtPen(canvas), step / 20, const Color(0xFF63E6BE));
        final outside = [
          for (final bounds in canvas.partBounds)
            if (bounds.left < allowedZone.left ||
                bounds.right > allowedZone.right)
              bounds,
        ];
        expect(outside, isEmpty, reason: 'at t = ${step / 20}');
      }
    });
  }
}
