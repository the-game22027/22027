import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/core/design/games/kinetic/kinetic_scripts.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';

const _games = [GameType.buzzer, GameType.vault, GameType.imposter];

/// The moments of the loop on the sheet: rest (what reduced motion shows), the build-up, the
/// peak and the settle.
const _moments = [0.3, 0.46, 0.53, 0.58, 0.66, 0.76];

void main() {
  testWidgets('every word plays its game: six moments of each loop', (
    tester,
  ) async {
    tester.view
      ..physicalSize = Size(1200 * 2, 110.0 * _games.length * 2)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: NightMatchColors.pitchNight,
          child: Column(
            children: [
              for (final gameType in _games)
                Row(
                  children: [
                    for (final moment in _moments) _frameOf(gameType, moment),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(Column),
      matchesGoldenFile('goldens/kinetic_word_frames.png'),
    );
  });
}

Widget _frameOf(GameType gameType, double moment) => Container(
  width: 200,
  height: 110,
  decoration: BoxDecoration(
    border: Border.all(color: NightMatchColors.faintLine),
  ),
  child: CustomPaint(
    painter: buildKineticWordPainterOfGame(
      gameType,
      AlwaysStoppedAnimation(moment),
    ),
  ),
);
