// EXCLUSIVE (انفرادة) in a private room of three test accounts on the local backend (08 §23):
// each account is its own device with its own socket, because rooms have no bots (03 §3.5).
// Three rounds, so each player is captain once. Round 1 plays a clash, a wrong name, a «قريتك»
// that hits and burns an exclusive, and a socket dropped while writing; rounds 2 and 3 are
// plain. Needs the dev-0017 bundle imported and published; run by hand, see README.md.
@Tags(['live'])
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_parts.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal_reader.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/actions/exclusive_actions.dart';

import 'live_backend.dart';
import 'support/exclusive_answer_key.dart';
import 'support/exclusive_room_moves.dart';
import 'support/game_types.dart';
import 'support/live_room.dart';

const _roundCount = 3;

void main() {
  setUpAll(stopUnlessLiveBackendIsReachable);

  test(
    'three accounts in a room: clash, wrong name, a read that burns, a resync, every player captain once',
    () async {
      final key = ExclusiveAnswerKey.load();
      final seats = await startLiveRoomBattle(
        gameType: GameType.exclusive,
        roundCount: _roundCount,
      );
      final (a, b, c) = (seats[0], seats[1], seats[2]);
      final order = <String>[];

      for (var roundNo = 1; roundNo <= _roundCount; roundNo++) {
        // Everyone sees the same three lists; the captain of the round picks one.
        for (final seat in seats) {
          await seat.waitFor(
            (s) =>
                s.battle?.currentRound is ExclusiveRound &&
                s.battle!.currentRound!.roundNo == roundNo,
            timeout: const Duration(seconds: 45),
          );
        }
        final start = a.roundAs<ExclusiveRound>();
        expect(start.lists, hasLength(3));
        expect(start.lists.every((list) => list.answerCount != null), isTrue);
        if (order.isEmpty) order.addAll(start.order);
        expect(
          start.captainId,
          order[roundNo - 1],
          reason: 'the captain rotates',
        );
        final captain = seats.firstWhere(
          (s) => s.participantId == start.captainId,
        );
        final nonCaptain = seats.firstWhere((s) => s != captain);
        final refused = await nonCaptain.controller.exclusive.pickList(0);
        expect(refused, isA<BattleCommandRejected>());
        expect((refused as BattleCommandRejected).code, 'NOT_CAPTAIN');

        final pickedList = roundNo - 1;
        expect(
          await captain.controller.exclusive.pickList(pickedList),
          isA<BattleCommandAccepted>(),
        );
        for (final seat in seats) {
          await seat.waitFor(
            (s) =>
                (s.battle?.currentRound as ExclusiveRound?)?.phase ==
                ExclusivePhase.writing,
          );
        }
        final names = key.namesOfPickedList(
          titlesOfThreeLists: [for (final list in start.lists) list.title],
          pickedList: pickedList,
        );
        expect(
          names.length,
          greaterThanOrEqualTo(4),
          reason: 'a list with names to type',
        );

        if (roundNo == 1) {
          await writeRoundOne(a, b, c, names);
        } else {
          await writeOneNameEach(seats, names);
        }
        for (final seat in seats) {
          expect(
            await seat.controller.exclusive.lockEntries(),
            isA<BattleCommandAccepted>(),
          );
        }
        for (final seat in seats) {
          await seat.waitFor(
            (s) => s.battle!.finishedRounds.any(
              (round) => round.roundNo == roundNo,
            ),
          );
        }
        final reveal = readExclusiveReveal(a.battle.finishedRounds.last.reveal);
        if (roundNo == 1) {
          expectRoundOneReveal(reveal, a, b, c, names);
        } else {
          expectThreeExclusives(reveal, seats);
        }
      }

      for (final seat in seats) {
        await seat.waitFor((s) => s.battle?.isFinished ?? false);
      }
      final completion = a.battle.completion!;
      expect(completion.endReason, 'COMPLETED');
      expect(completion.placements, hasLength(3));
      expect(a.battle.finishedRounds, hasLength(_roundCount));
      // Round 1: A 0, B 5, C 1. Rounds 2 and 3: +2 each, so A 4, B 9, C 5.
      expect(a.battle.scores, {
        a.participantId: 4,
        b.participantId: 9,
        c.participantId: 5,
      });
      expect(completion.placements.first.participantId, b.participantId);
      for (final seat in seats) {
        expect(
          seat.player.unreadableEvents,
          isEmpty,
          reason: '${seat.label}: unreadable events',
        );
        expect(seat.battle.needsResync, isFalse);
        if (seat != c) {
          expect(
            seat.seqGapWatch.gaps,
            isEmpty,
            reason: '${seat.label}: seq gaps',
          );
        }
      }
      // ignore: avoid_print
      print(
        'EXCLUSIVE room: ${a.battle.scores}, placements ${completion.placements.map((p) => p.placement)}',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
