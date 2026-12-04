import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/who_holds/presentation/views/meen_end_view.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_card.dart';

import 'who_holds_screen_fixtures.dart';

void main() {
  for (final code in ['ar', 'en']) {
    final locale = Locale(code);
    final isAr = code == 'ar';
    String golden(String name) => 'goldens/meen_${name}_$code.png';

    testWidgets('MeenEnd golden ($code)', (tester) async {
      await pumpWhoHoldsScreen(
        tester,
        MeenEndView(
          battle: buildWhoHoldsRoom(
            isArabic: isAr,
            completion: sampleCompletion(),
          ),
          summary: sampleEndSummary(isArabic: isAr),
          roomCode: 'K7M2QX',
          onPlayAnother: () {},
          onBackToRoom: () {},
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MeenEndView),
        matchesGoldenFile(golden('end')),
      );
    });

    testWidgets('MeenCard looks golden ($code)', (tester) async {
      final cards = sampleRivalCards(isArabic: isAr);
      final mine = sampleMyCard(isArabic: isAr, open: const {0, 2});
      await pumpWhoHoldsScreen(
        tester,
        Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              MeenCard(
                look: MeenCardLook.picking,
                playerName: isAr ? 'كريم' : 'Karim',
                score: 9,
              ),
              const SizedBox(height: 8),
              MeenCard(
                look: MeenCardLook.survived,
                playerName: isAr ? 'أنت' : 'You',
                score: 8,
                shownLabel: mine.shown!.label,
                hiddenLabel: mine.hidden!.label,
                tiles: mine.tiles,
                answer: mine.entityName,
              ),
              const SizedBox(height: 8),
              MeenCard(
                look: MeenCardLook.caught,
                playerName: isAr ? 'كريم' : 'Karim',
                score: 9,
                shownLabel: cards['karim']!.shown.label,
                tiles: cards['karim']!.tiles,
                answer: isAr ? 'دروجبا' : 'Drogba',
              ),
            ],
          ),
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile(golden('cards')),
      );
    });
  }
}
