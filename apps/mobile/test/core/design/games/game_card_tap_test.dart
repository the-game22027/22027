import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_game/app/theme.dart';
import 'package:the_game/core/design/games/game_card.dart';
import 'package:the_game/core/design/games/game_card_parts.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

void main() {
  testWidgets(
    'a tap anywhere on the card opens the game; the (i) only shows how to play',
    (tester) async {
      var opened = 0;
      var guideShown = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNightMatchTheme(),
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 180,
                child: GameCard(
                  gameType: GameType.grid,
                  name: 'جريد',
                  seatsLabel: '1v1',
                  onOpen: () => opened++,
                  onShowHowToPlay: () => guideShown++,
                ),
              ),
            ),
          ),
        ),
      );
      final card = tester.getRect(find.byType(GameCard));

      // The footer, which the old ink did not cover.
      await tester.tapAt(Offset(card.center.dx, card.bottom - 8));
      expect(opened, 1);
      // The scene.
      await tester.tapAt(Offset(card.center.dx, card.top + 40));
      expect(opened, 2);

      await tester.tap(find.byType(GameCardHowToPlayButton));
      expect(guideShown, 1);
      expect(opened, 2);
    },
  );

  testWidgets('pressing the card sinks the whole card, the scene included', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildNightMatchTheme(),
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 180,
              child: GameCard(
                gameType: GameType.grid,
                name: 'جريد',
                seatsLabel: '1v1',
                onOpen: () {},
                onShowHowToPlay: () {},
              ),
            ),
          ),
        ),
      ),
    );
    final card = tester.getRect(find.byType(GameCard));
    final gesture = await tester.startGesture(
      Offset(card.center.dx, card.top + 40),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      0.96,
    );

    await gesture.up();
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
  });
}
