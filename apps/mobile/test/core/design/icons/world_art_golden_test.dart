import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/design/icons/world_art.dart';
import 'package:the_game/core/design/icons/world_art_cache.dart';
import 'package:the_game/core/design/icons/world_arts.dart';

Widget _phone(WorldArts art) => Directionality(
  textDirection: TextDirection.rtl,
  child: ColoredBox(color: art.baseColor, child: WorldArt(art)),
);

void main() {
  setUp(WorldArtCache.clearForTests);

  for (final art in WorldArts.values) {
    testWidgets('${art.fileName} paints on the first frame, as its artboard', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_phone(art));
      final context = tester.element(find.byType(WorldArt));
      await tester.runAsync(() => WorldArtCache.precacheAll(context));

      // A fresh widget after the precache: no waiting, no second frame.
      await tester.pumpWidget(_phone(art), duration: Duration.zero);
      await expectLater(
        find.byType(WorldArt),
        matchesGoldenFile('goldens/world_${art.fileName}.png'),
      );
    });
  }
}
