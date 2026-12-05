import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/design/games/art/game_art.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';

void main() {
  testWidgets('every playable game has its scene (artboard GameArt)', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(780, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            children: [
              for (final gameType in playableGameTypes)
                SizedBox(
                  width: 390,
                  height: 200,
                  child: GameArt(gameType: gameType),
                ),
            ],
          ),
        ),
      ),
    );

    await expectLater(
      find.byType(Wrap),
      matchesGoldenFile('goldens/game_art_all.png'),
    );
  });

  for (final isMotionOff in [true, false]) {
    testWidgets(
      'a scene runs a ticker only with motion on (off: $isMotionOff)',
      (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: isMotionOff),
            child: const Directionality(
              textDirection: TextDirection.ltr,
              child: GameArt(gameType: GameType.vault),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.binding.transientCallbackCount, isMotionOff ? 0 : 1);
      },
    );
  }
}
