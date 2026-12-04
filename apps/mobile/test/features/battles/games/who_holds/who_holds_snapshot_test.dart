import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/parsers/battle_snapshot_reader.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';

import '../../support/battle_fixtures.dart';
import '../../support/battle_state_helpers.dart';
import 'who_holds_fixtures.dart';

Map<String, Object?> _snapshot(Map<String, Object?> round) => {
  'status': 'IN_PROGRESS',
  'gameType': 'WHO_HOLDS',
  'mode': 'ROOM',
  'players': [humanPlayerJson, botPlayerJson],
  'currentRound': round,
  'rounds': <Object>[],
  'scores': <Object>[],
  'seq': 10,
};

Map<String, Object?> _round({
  required String phase,
  required List<Map<String, Object?>> seats,
  List<Map<String, Object?>> cards = const [],
  Map<String, Object?>? myCard,
  Map<String, Object?>? pendingConditions,
  String? chooseDeadlineAt,
  String? repickDeadlineAt,
  String? nextFlipAt,
  String? lockedUntil,
  String? endReason,
  Map<String, Object?>? reveal,
}) => {
  'roundNo': 1,
  'phase': phase,
  'hostParticipantId': 'p-human',
  'pickDeadlineAt': '2026-12-04T12:01:00.000Z',
  'chooseDeadlineAt': chooseDeadlineAt,
  'repickDeadlineAt': repickDeadlineAt,
  'nextFlipAt': nextFlipAt,
  'lockedUntil': lockedUntil,
  'endsAt': null,
  'flipMs': 5000,
  'starAt': 15,
  'wrongLockMs': 4000,
  'seats': seats,
  'cards': cards,
  'myCard': myCard,
  'pendingConditions': pendingConditions,
  'endReason': ?endReason,
  'reveal': ?reveal,
};

WhoHoldsRound _restore(Map<String, Object?> round) =>
    applyBattleSnapshot(foundBattle(), _snapshot(round)).currentRound!
        as WhoHoldsRound;

void main() {
  test('resync in PICKING phase restores pending conditions', () {
    final round = _restore(
      _round(
        phase: 'PICKING',
        seats: [
          {
            'participantId': 'p-human',
            'state': 'PICKING',
            'stars': 0,
            'count': 0,
          },
          {'participantId': 'p-bot', 'state': 'READY', 'stars': 0, 'count': 0},
        ],
        pendingConditions: whoHoldsConditions(),
      ),
    );
    expect(round.phase, WhoHoldsPhase.picking);
    expect(round.seatOf('p-human').state, WhoHoldsSeatState.picking);
    expect(round.seatOf('p-bot').state, WhoHoldsSeatState.ready);
    expect(round.pendingConditions?.broader, 0);
  });

  test('resync while CHOOSING restores myCard facts and chooseDeadlineAt', () {
    final round = _restore(
      _round(
        phase: 'PICKING',
        chooseDeadlineAt: '2026-12-04T12:00:30.000Z',
        seats: [
          {
            'participantId': 'p-human',
            'state': 'CHOOSING',
            'stars': 0,
            'count': 0,
          },
          {'participantId': 'p-bot', 'state': 'READY', 'stars': 0, 'count': 0},
        ],
        pendingConditions: whoHoldsConditions(),
        myCard: {
          'cardNo': null,
          'entity': {'id': 'ent-zidane', 'name': 'زيدان'},
          'facts': [
            {
              'axis': 'NATION',
              'value': {'label': 'فرنسا'},
            },
            {
              'axis': 'BORN',
              'value': {'number': 1972},
            },
          ],
          'conditions': [
            whoHoldsCond('club:juventus', 'club', 'لعب في يوفنتوس'),
            whoHoldsCond('honour:ballon-dor', 'honour', 'كسب الكرة الذهبية'),
          ],
          'shown': null,
          'hidden': null,
          'tiles': <Object?>[],
          'auto': false,
        },
      ),
    );
    expect(round.seatOf('p-human').state, WhoHoldsSeatState.choosing);
    expect(round.myCard?.entityName, 'زيدان');
    expect(round.myCard?.facts, hasLength(2));
    expect(round.chooseDeadlineAt, DateTime.utc(2026, 12, 4, 12, 0, 30));
  });

  test('resync in PLAYING phase restores table cards, lockout, and repick', () {
    final round = _restore(
      _round(
        phase: 'PLAYING',
        nextFlipAt: '2026-12-04T12:02:05.000Z',
        lockedUntil: '2026-12-04T12:02:04.000Z',
        repickDeadlineAt: '2026-12-04T12:02:20.000Z',
        seats: [
          {
            'participantId': 'p-human',
            'state': 'PICKING',
            'stars': 1,
            'count': 6,
          },
          {
            'participantId': 'p-bot',
            'state': 'ON_TABLE',
            'stars': 0,
            'count': 9,
          },
        ],
        cards: [whoHoldsPublicCard()],
        pendingConditions: whoHoldsConditions(repick: true),
      ),
    );
    expect(round.phase, WhoHoldsPhase.playing);
    expect(round.seatOf('p-human').stars, 1);
    expect(round.seatOf('p-human').count, 6);
    expect(round.lockedUntil, DateTime.utc(2026, 12, 4, 12, 2, 4));
    expect(round.pendingConditions?.isRepick, isTrue);
    expect(round.cardOf('p-bot')?.entityName, isNull);
  });

  test('resync in ENDED phase restores end summary and fastest catch', () {
    final result = whoHoldsRoundResult();
    final round = _restore(
      _round(
        phase: 'ENDED',
        seats: [
          {
            'participantId': 'p-human',
            'state': 'ON_TABLE',
            'stars': 2,
            'count': 7,
          },
          {
            'participantId': 'p-bot',
            'state': 'ON_TABLE',
            'stars': 1,
            'count': 9,
          },
        ],
        endReason: 'HOST_ENDED',
        reveal: result['reveal']! as Map<String, Object?>,
      ),
    );
    expect(round.phase, WhoHoldsPhase.ended);
    expect(round.endReason, 'HOST_ENDED');
    expect(round.endSummary?.players, hasLength(3));
    expect(round.endSummary?.fastestCatch?.entityName, 'زيدان');
  });
}
