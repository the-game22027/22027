import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/parsers/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_round.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_state_helpers.dart';

void main() {
  group('a thread', () {
    BattleState playThreadRooms() => applyAll(foundBattle(), [
      event('round:start', 2, {
        'roundNo': 1,
        'gameType': 'THREAD',
        'roomCount': 5,
        'room': {
          'room': 0,
          'question': 'من فاز بنهائي 2014؟',
          'jumping': false,
          'hintAt': '2026-11-12T10:00:20.000Z',
        },
        'roundDeadlineAt': '2026-11-12T10:02:30.000Z',
        'jumpsLeft': 1,
      }),
      event('thread:locked', 3, {
        'roundNo': 1,
        'participantId': 'p-human',
        'lockedUntil': '2026-11-12T10:00:13.000Z',
      }),
      event('thread:progress', 4, {
        'roundNo': 1,
        'participantId': 'p-bot',
        'room': 1,
        'jumped': false,
      }),
      event('thread:progress', 5, {
        'roundNo': 1,
        'participantId': 'p-human',
        'room': 1,
        'jumped': false,
        'question': {
          'room': 1,
          'question': 'من واجههم في ذلك النهائي؟',
          'jumping': false,
          'hintAt': '2026-11-12T10:00:35.000Z',
        },
      }),
    ]);

    test(
      'my right answer brings my next question; the bot shows only as a room number',
      () {
        final round = playThreadRooms().currentRound! as ThreadRound;
        expect(round.yourRoom?.room, 1);
        expect(round.yourRoom?.question, 'من واجههم في ذلك النهائي؟');
        expect(round.yourLockedUntil, isNull);
        expect(round.roomsByParticipant, {'p-human': 1, 'p-bot': 1});
      },
    );

    test(
      'a jump marks me as jumping and spends it; a wrong answer then ends the jump',
      () {
        final jumped = applyAll(playThreadRooms(), [
          event('thread:jumped', 6, {
            'roundNo': 1,
            'participantId': 'p-human',
            'room': 1,
            'question': {
              'room': 1,
              'question': 'من سجّل أول هدف لصالح الفريق الذي واجههم؟',
              'jumping': true,
              'hop': 'FIRST_SCORER',
              'hintAt': '2026-11-12T10:00:50.000Z',
            },
          }),
        ]);
        final jumping = jumped.currentRound! as ThreadRound;
        expect(jumping.jumpsLeft, 0);
        expect(jumping.yourRoom?.isJumping, isTrue);
        expect(jumping.yourRoom?.letter, isNull);
        expect(jumping.yourRoom?.hintAt, DateTime.utc(2026, 11, 12, 10, 0, 50));
        expect(jumping.yourRoom?.hop, 'FIRST_SCORER');

        final missed =
            applyAll(jumped, [
                  event('thread:locked', 7, {
                    'roundNo': 1,
                    'participantId': 'p-human',
                    'lockedUntil': '2026-11-12T10:00:40.000Z',
                    'question': {
                      'room': 1,
                      'question': 'من واجههم في ذلك النهائي؟',
                      'jumping': false,
                      'hop': 'FINAL_OPPONENT',
                      'hintAt': '2026-11-12T10:00:35.000Z',
                    },
                  }),
                  event('thread:hint', 8, {
                    'roundNo': 1,
                    'participantId': 'p-human',
                    'room': 1,
                    'letter': 'أ',
                  }),
                ]).currentRound!
                as ThreadRound;
        expect(missed.yourRoom?.isJumping, isFalse);
        expect(missed.yourRoom?.question, 'من واجههم في ذلك النهائي؟');
        expect(missed.yourLockedUntil, DateTime.utc(2026, 11, 12, 10, 0, 40));
        expect(missed.yourRoom?.letter, 'أ');
        expect(
          missed.yourRoom?.hop,
          'FINAL_OPPONENT',
          reason: 'the hint keeps the hop',
        );
      },
    );

    test(
      'the rival\'s lockouts and jump are counted; my right jump marks the room it skipped',
      () {
        final round =
            applyAll(playThreadRooms(), [
                  event('thread:locked', 6, {
                    'roundNo': 1,
                    'participantId': 'p-bot',
                    'lockedUntil': '2026-11-12T10:00:30.000Z',
                  }),
                  event('thread:jumped', 7, {
                    'roundNo': 1,
                    'participantId': 'p-bot',
                    'room': 1,
                  }),
                  event('thread:progress', 8, {
                    'roundNo': 1,
                    'participantId': 'p-human',
                    'room': 3,
                    'jumped': true,
                    'question': {
                      'room': 3,
                      'question': 'ما جنسيته؟',
                      'jumping': false,
                      'hintAt': '2026-11-12T10:01:00.000Z',
                    },
                  }),
                ]).currentRound!
                as ThreadRound;
        expect(
          round.lockedUntilByParticipant['p-bot'],
          DateTime.utc(2026, 11, 12, 10, 0, 30),
        );
        expect(round.wrongAnswersByParticipant, {'p-human': 1, 'p-bot': 1});
        expect(round.jumpUsedBy, {'p-bot'});
        expect(round.jumpsLeft, 1);
        expect(round.yourJumpedFromRoom, 1);
        expect(round.roomsByParticipant['p-human'], 3);
      },
    );

    test(
      'a snapshot restores my room, the rooms of everyone and my lockout',
      () {
        final restored = applyBattleSnapshot(playThreadRooms(), {
          'status': 'IN_PROGRESS',
          'gameType': 'THREAD',
          'mode': 'MATCHMAKING',
          'players': [humanPlayerJson, botPlayerJson],
          'currentRound': {
            'roundNo': 1,
            'roomCount': 5,
            'room': {
              'room': 3,
              'question': 'ما جنسيته؟',
              'jumping': false,
              'hintAt': null,
              'letter': 'إ',
            },
            'jumpsLeft': 0,
            'lockedUntil': '2026-11-12T10:01:00.000Z',
            'rooms': {'p-human': 3, 'p-bot': 4},
            'roundDeadlineAt': '2026-11-12T10:02:30.000Z',
            'phase': 'OPEN',
          },
          'rounds': <Object>[],
          'scores': <Object>[],
          'seq': 9,
        });
        final round = restored.currentRound! as ThreadRound;
        expect(round.yourRoom?.letter, 'إ');
        expect(round.roomsByParticipant['p-bot'], 4);
        expect(round.yourLockedUntil, DateTime.utc(2026, 11, 12, 10, 1));
        expect(round.isClosed, isFalse);
      },
    );
  });
}
