import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';

import '../../support/battle_session_harness.dart';
import 'auction_screen_fixtures.dart';

/// `AuctionResult`: the round as last seen, then the server's reveal.
void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';
    for (final (name, outcome, bid, saidBy, winners, points) in [
      (
        'result_proved',
        'PROVED',
        5,
        {0: 'p-human', 1: 'p-human', 4: 'p-human', 3: 'p-human', 6: 'p-human'},
        ['p-human'],
        1,
      ),
      (
        'result_stolen',
        'STOLEN',
        6,
        {0: 'p-bot', 1: 'p-bot', 4: 'p-bot', 6: 'p-bot', 3: 'p-human'},
        ['p-human'],
        1,
      ),
      (
        'result_bust',
        'BUST',
        6,
        {0: 'p-bot', 1: 'p-bot', 4: 'p-bot'},
        <String>[],
        0,
      ),
    ]) {
      testWidgets('AuctionResult $name ($lang)', (tester) async {
        final show = await pumpAuctionScreen(
          tester,
          BattleSessionHarness(),
          locale: locale,
        );
        await show(
          buildAuctionBattleState(
            isArabic: isAr,
            currentRound: buildAuctionRound(
              isAr,
              phase: AuctionPhase.bidding,
              pickedList: 0,
            ),
          ),
        );
        await show(
          buildAuctionBattleState(
            isArabic: isAr,
            finishedRounds: [
              buildAuctionEnded(
                isAr,
                outcome: outcome,
                bid: bid,
                saidBy: saidBy,
                winners: winners,
                pointsForYou: points,
              ),
            ],
          ),
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/auction_${name}_$lang.png'),
        );
      });
    }
  }
}
