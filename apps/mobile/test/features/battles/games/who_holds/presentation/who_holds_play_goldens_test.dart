import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_summary.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/views/meen_play_view.dart';

import 'who_holds_screen_fixtures.dart';

MeenPlayView _playView(
  bool isAr,
  WhoHoldsRound round, {
  String? lastWrongGuess,
  String? initialTargetId,
}) => MeenPlayView(
  battle: buildWhoHoldsRoom(isArabic: isAr),
  round: round,
  roomCode: 'K7M2QX',
  lastWrongGuess: lastWrongGuess,
  initialTargetId: initialTargetId,
  onGuess: (_, _, _) {},
  onRepick: (_) {},
  onShowCondition: (_) {},
  onEndMatch: () {},
  onDismissStar: () {},
);

void main() {
  for (final code in ['ar', 'en']) {
    final locale = Locale(code);
    final isAr = code == 'ar';
    String golden(String name) => 'goldens/meen_play_${name}_$code.png';
    WhoHoldsPendingConditions repick() => WhoHoldsPendingConditions(
      conditions: sampleConditions(isArabic: isAr),
      broader: 0,
      deadlineAt: whoHoldsNow.add(const Duration(seconds: 18)),
      isRepick: true,
    );

    testWidgets('MeenPlay play golden ($code)', (tester) async {
      await pumpWhoHoldsScreen(
        tester,
        _playView(
          isAr,
          samplePlayRound(
            isArabic: isAr,
            myCard: sampleMyCard(isArabic: isAr),
          ),
          initialTargetId: 'karim',
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MeenPlayView),
        matchesGoldenFile(golden('play')),
      );
    });

    testWidgets('MeenPlay locked golden ($code)', (tester) async {
      await pumpWhoHoldsScreen(
        tester,
        _playView(
          isAr,
          samplePlayRound(
            isArabic: isAr,
            myCard: sampleMyCard(isArabic: isAr),
            lockedUntil: whoHoldsNow.add(const Duration(seconds: 3)),
          ),
          lastWrongGuess: isAr ? 'أنيلكا' : 'Anelka',
          initialTargetId: 'karim',
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MeenPlayView),
        matchesGoldenFile(golden('locked')),
      );
    });

    testWidgets('MeenPlay right golden ($code)', (tester) async {
      final cards = sampleRivalCards(isArabic: isAr);
      final caughtKarim = cards.remove('karim')!;
      await pumpWhoHoldsScreen(
        tester,
        _playView(
          isAr,
          samplePlayRound(
            isArabic: isAr,
            cards: cards,
            recentCaught: {
              'karim': WhoHoldsCaughtCard(
                card: caughtKarim,
                guesserId: 'me',
                entityName: isAr ? 'دروجبا' : 'Drogba',
                points: 3,
              ),
            },
            lastNotice: WhoHoldsNotice(
              kind: WhoHoldsNoticeKind.right,
              guesserId: 'me',
              participantId: 'karim',
              entityName: isAr ? 'دروجبا' : 'Drogba',
              points: 3,
            ),
          ),
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MeenPlayView),
        matchesGoldenFile(golden('right')),
      );
    });

    testWidgets('MeenPlay caught golden ($code)', (tester) async {
      await pumpWhoHoldsScreen(
        tester,
        _playView(
          isAr,
          samplePlayRound(
            isArabic: isAr,
            mySeatState: WhoHoldsSeatState.picking,
            pendingConditions: repick(),
            lastNotice: WhoHoldsNotice(
              kind: WhoHoldsNoticeKind.caught,
              guesserId: 'mariam',
              participantId: 'me',
              entityName: isAr ? 'زيدان' : 'Zidane',
              points: 3,
            ),
          ),
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MeenPlayView),
        matchesGoldenFile(golden('caught')),
      );
    });

    testWidgets('MeenPlay survived golden ($code)', (tester) async {
      await pumpWhoHoldsScreen(
        tester,
        _playView(
          isAr,
          samplePlayRound(
            isArabic: isAr,
            mySeatState: WhoHoldsSeatState.picking,
            pendingConditions: repick(),
            lastNotice: WhoHoldsNotice(
              kind: WhoHoldsNoticeKind.survived,
              participantId: 'me',
              entityName: isAr ? 'زيدان' : 'Zidane',
              points: 2,
            ),
          ),
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MeenPlayView),
        matchesGoldenFile(golden('survived')),
      );
    });

    testWidgets('MeenPlay star golden ($code)', (tester) async {
      await pumpWhoHoldsScreen(
        tester,
        _playView(
          isAr,
          samplePlayRound(
            isArabic: isAr,
            starMoment: const WhoHoldsStarMoment(participantId: 'me', stars: 1),
          ),
        ),
        locale: locale,
      );
      await expectLater(
        find.byType(MeenPlayView),
        matchesGoldenFile(golden('star')),
      );
    });
  }
}
