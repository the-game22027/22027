// WHO_HOLDS (مين معاه؟) in a private room of three test accounts on the local backend (08 §24):
// refused pick then accepted pick, resync while picking, wrong guess + lockout, right guess,
// re-pick during play, resync while playing, and host end. Run by hand; never in CI.
@Tags(['live'])
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/actions/who_holds_actions.dart';

import 'live_backend.dart';
import 'support/game_types.dart';
import 'support/live_room.dart';
import 'support/who_holds_answer_key.dart';

void main() {
  setUpAll(stopUnlessLiveBackendIsReachable);

  test(
    'three accounts: refusal, accept, picking resync, lockout, right guess, repick, play resync, host end',
    () async {
      final key = WhoHoldsAnswerKey.load();
      final seats = await startLiveRoomBattle(
        gameType: GameType.whoHolds,
        roundCount: 1,
      );
      final (a, b, c) = (seats[0], seats[1], seats[2]);

      for (final seat in seats) {
        await seat.waitFor(
          (s) =>
              s.battle?.currentRound is WhoHoldsRound &&
              (s.battle!.currentRound! as WhoHoldsRound).pendingConditions !=
                  null,
          timeout: const Duration(seconds: 45),
        );
      }

      // 1. Resync while picking preserves private pending conditions.
      await dropAndResyncWhoHolds(c);
      expect(c.roundAs<WhoHoldsRound>().phase, WhoHoldsPhase.picking);
      expect(
        c.roundAs<WhoHoldsRound>().pendingConditions?.conditions,
        hasLength(2),
      );

      // 2. Host tries a failing pick (PLAYER_MISSES_CONDITION), then accepts a valid player.
      final badPick = await a.controller.whoHolds.pickCard(
        key.findFailingPlayer(whoHoldsCondIds(a)),
      );
      expect(badPick.accepted, isFalse);
      expect(badPick.refusalCode, 'PLAYER_MISSES_CONDITION');
      expect(badPick.missingConditions, isNotEmpty);

      final taken = <String>{};
      final picks = <LiveRoomSeat, String>{};
      for (final seat in seats) {
        picks[seat] = await pickAcceptedWhoHolds(seat, key, taken);
        expect(
          await seat.controller.whoHolds.showCondition(0),
          isA<BattleCommandAccepted>(),
        );
      }

      for (final seat in seats) {
        await seat.waitFor(
          (s) =>
              (s.battle?.currentRound as WhoHoldsRound?)?.phase ==
              WhoHoldsPhase.playing,
        );
      }

      // 3. Wrong guess locks out the guesser; second guess during lockout is LOCKED_OUT.
      final aCardNo = b
          .roundAs<WhoHoldsRound>()
          .cardOf(a.participantId)!
          .cardNo;
      final wrong = await b.controller.whoHolds.guessCard(
        targetId: a.participantId,
        cardNo: aCardNo,
        text: key.findDifferentPlayer(picks[a]!),
      );
      expect(wrong.verdict, 'WRONG');
      expect(wrong.lockedUntil, isNotNull);

      final locked = await b.controller.whoHolds.guessCard(
        targetId: a.participantId,
        cardNo: aCardNo,
        text: picks[a]!,
      );
      expect(locked.accepted, isFalse);
      expect(locked.refusalCode, 'HAND_LOCKED');

      // 4. Right guess scores +3 and deals repick conditions to B.
      final bCardNo = a
          .roundAs<WhoHoldsRound>()
          .cardOf(b.participantId)!
          .cardNo;
      final right = await a.controller.whoHolds.guessCard(
        targetId: b.participantId,
        cardNo: bCardNo,
        text: picks[b]!,
      );
      expect(right.verdict, 'RIGHT');

      await b.waitFor(
        (s) =>
            (s.battle?.currentRound as WhoHoldsRound?)
                ?.pendingConditions
                ?.isRepick ==
            true,
      );

      // 5. B re-picks during play and puts a new card back on the table.
      await pickAcceptedWhoHolds(b, key, taken);
      expect(
        await b.controller.whoHolds.showCondition(0),
        isA<BattleCommandAccepted>(),
      );
      await a.waitFor(
        (s) =>
            ((s.battle?.currentRound as WhoHoldsRound?)
                    ?.cardOf(b.participantId)
                    ?.cardNo ??
                0) >
            bCardNo,
      );

      // 6. Resync while playing restores cards without leaking rival names.
      await dropAndResyncWhoHolds(c);
      final cPlay = c.roundAs<WhoHoldsRound>();
      expect(cPlay.phase, WhoHoldsPhase.playing);
      expect(cPlay.myCard?.entityName, isNotEmpty);
      expect(cPlay.cardOf(a.participantId)?.entityName, isNull);
      expect(cPlay.seatOf(a.participantId).count, greaterThanOrEqualTo(3));

      // 7. Non-host cannot end; host ends the room cleanly.
      final notHost = await b.controller.whoHolds.endMatch();
      expect((notHost as BattleCommandRejected).code, 'NOT_ROOM_HOST');

      expect(
        await a.controller.whoHolds.endMatch(),
        isA<BattleCommandAccepted>(),
      );
      for (final seat in seats) {
        await seat.waitFor((s) => s.battle?.isFinished ?? false);
        expect(seat.battle.completion?.endReason, 'COMPLETED');
        expect(seat.battle.completion?.placements, hasLength(3));
        expect(seat.battle.finishedRounds, hasLength(1));
        expect(seat.player.unreadableEvents, isEmpty);
        expect(seat.battle.needsResync, isFalse);
        if (seat != c) expect(seat.seqGapWatch.gaps, isEmpty);
      }
      // ignore: avoid_print
      print(
        'WHO_HOLDS live room: scores=${a.battle.scores}, endReason=${a.battle.completion?.endReason}',
      );
    },
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
