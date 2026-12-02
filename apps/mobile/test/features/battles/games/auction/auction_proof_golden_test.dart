import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/auction/domain/events/auction_events.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';
import 'auction_golden_helper.dart';
import 'auction_sample_round.dart';
import 'auction_screen_fixtures.dart';

void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    final lang = locale.languageCode;
    final isAr = lang == 'ar';
    Future<void> shows(WidgetTester tester, String name, AuctionRound round) =>
        expectAuctionGolden(tester, locale, name, round);
    final names = auctionSampleNames(isAr);
    AuctionAnswered right(String by, int index, int found, [int strikes = 0]) =>
        auctionAnswer(
          by,
          AuctionAnswerOutcome.correct,
          found,
          strikes,
          player: names[index],
        );

    testWidgets('AuctionProve ($lang)', (tester) async {
      await shows(
        tester,
        'prove',
        buildAuctionRound(
          isAr,
          phase: AuctionPhase.proving,
          pickedList: 0,
          prover: 'p-human',
          amount: 5,
          maxWrong: 3,
          deadlineSecond: 28,
          strikes: 1,
          feed: [
            right('p-human', 0, 1),
            right('p-human', 1, 2),
            right('p-human', 4, 3),
            auctionAnswer(
              'p-human',
              AuctionAnswerOutcome.wrong,
              3,
              1,
              player: auctionOutsider('jota', 'دييغو جوتا', 'Diogo Jota', isAr),
            ),
          ],
        ),
      );
    });

    testWidgets('AuctionAllIn ($lang)', (tester) async {
      await shows(
        tester,
        'all_in',
        buildAuctionRound(
          isAr,
          phase: AuctionPhase.proving,
          pickedList: 1,
          prover: 'p-human',
          amount: 6,
          isAllIn: true,
          maxWrong: 1,
          deadlineSecond: 34,
          feed: [
            right('p-human', 0, 1),
            right('p-human', 1, 2),
            right('p-human', 2, 3),
          ],
        ),
      );
    });

    testWidgets('AuctionRivalProve ($lang)', (tester) async {
      await shows(
        tester,
        'rival_prove',
        buildAuctionRound(
          isAr,
          phase: AuctionPhase.proving,
          pickedList: 0,
          prover: 'p-bot',
          amount: 6,
          maxWrong: 3,
          deadlineSecond: 21,
          strikes: 2,
          feed: [
            right('p-bot', 0, 1),
            right('p-bot', 1, 2),
            auctionAnswer(
              'p-bot',
              AuctionAnswerOutcome.wrong,
              2,
              1,
              player: auctionOutsider(
                'coutinho',
                'فيليبي كوتينيو',
                'Philippe Coutinho',
                isAr,
              ),
            ),
            right('p-bot', 4, 3, 1),
            auctionAnswer(
              'p-bot',
              AuctionAnswerOutcome.repeated,
              3,
              2,
              player: names[0],
            ),
          ],
        ),
      );
    });

    testWidgets('AuctionSteal ($lang)', (tester) async {
      await shows(
        tester,
        'steal',
        buildAuctionRound(
          isAr,
          phase: AuctionPhase.stealing,
          pickedList: 0,
          prover: 'p-bot',
          amount: 6,
          maxWrong: 3,
          deadlineSecond: 8,
          stealer: 'p-human',
          strikes: 3,
          feed: [
            right('p-bot', 0, 1),
            right('p-bot', 1, 2),
            right('p-bot', 4, 3),
            right('p-bot', 6, 4),
          ],
        ),
      );
    });

    testWidgets('AuctionSteal, the rival steals ($lang)', (tester) async {
      await shows(
        tester,
        'rival_steal',
        buildAuctionRound(
          isAr,
          phase: AuctionPhase.stealing,
          pickedList: 0,
          prover: 'p-human',
          amount: 6,
          maxWrong: 3,
          deadlineSecond: 8,
          stealer: 'p-bot',
          feed: [
            right('p-human', 0, 1),
            right('p-human', 1, 2),
            right('p-human', 4, 3),
          ],
        ),
      );
    });
  }
}
