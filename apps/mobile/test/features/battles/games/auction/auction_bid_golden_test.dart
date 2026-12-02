import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';

import 'auction_golden_helper.dart';
import 'auction_screen_fixtures.dart';

void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';
    Future<void> shows(WidgetTester tester, String name, AuctionRound round) =>
        expectAuctionGolden(tester, locale, name, round);
    const meBid3 = AuctionBid(participantId: 'p-human', amount: 3);
    const rivalBid4 = AuctionBid(participantId: 'p-bot', amount: 4);

    testWidgets('AuctionPick ($lang)', (tester) async {
      await shows(tester, 'pick', buildAuctionRound(isAr));
    });

    testWidgets('AuctionPick, the rival picks ($lang)', (tester) async {
      await shows(
        tester,
        'rival_pick',
        buildAuctionRound(isAr, picker: 'p-bot'),
      );
    });

    testWidgets('AuctionBid, your turn ($lang)', (tester) async {
      await shows(
        tester,
        'bid',
        buildAuctionRound(
          isAr,
          phase: AuctionPhase.bidding,
          pickedList: 0,
          bids: const [meBid3, rivalBid4],
          turn: 'p-human',
          deadlineSecond: 7,
        ),
      );
    });

    testWidgets('AuctionBid, the opening ($lang)', (tester) async {
      await shows(
        tester,
        'bid_open',
        buildAuctionRound(
          isAr,
          phase: AuctionPhase.bidding,
          pickedList: 0,
          turn: 'p-human',
          deadlineSecond: 8,
        ),
      );
    });

    testWidgets('AuctionBid, the rival decides ($lang)', (tester) async {
      await shows(
        tester,
        'bid_rival',
        buildAuctionRound(
          isAr,
          phase: AuctionPhase.bidding,
          pickedList: 0,
          bids: const [meBid3],
          turn: 'p-bot',
          deadlineSecond: 6,
        ),
      );
    });
  }
}
