import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_parser.dart';
import 'package:the_game/features/battles/games/exclusive/domain/events/exclusive_events.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_parts.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_reveal_reader.dart';

import '../../support/battle_fixtures.dart';
import 'exclusive_fixtures.dart';

void main() {
  test('the game type code is EXCLUSIVE', () {
    expect(findGameTypeByCode('EXCLUSIVE'), GameType.exclusive);
    expect(convertGameTypeToCode(GameType.exclusive), 'EXCLUSIVE');
  });

  test(
    'round:start has the captain, the order and three lists with counts',
    () {
      final started =
          parseBattleServerEvent(
                'round:start',
                battleEnvelope('round:start', 2, exclusiveRoundStart()),
              )
              as ExclusiveRoundStarted;
      expect(started.captainId, 'p-bot');
      expect(started.order, ['p-human', 'p-bot', 'p-third']);
      expect(started.lists.map((list) => list.answerCount), [14, 9, 23]);
      expect(started.lists.first.title, 'الفايزين بالكرة الذهبية');
    },
  );

  test('a list without an answer count is read as unknown, not zero', () {
    final started =
        parseBattleServerEvent(
              'round:start',
              battleEnvelope('round:start', 2, {
                ...exclusiveRoundStart(),
                'lists': [
                  {'title': 'A'},
                  {'title': 'B'},
                  {'title': 'C'},
                ],
              }),
            )
            as ExclusiveRoundStarted;
    expect(started.lists.map((list) => list.answerCount), [null, null, null]);
  });

  test('exclusive:picked has the slots, the read slot and the deadline', () {
    final picked =
        (parseBattleServerEvent(
                  'exclusive:picked',
                  battleEnvelope('exclusive:picked', 3, exclusivePicked()),
                )
                as ExclusiveListPicked)
            .picked;
    expect(picked.slots, 3);
    expect(picked.readSlot, 2);
    expect(picked.readsPerRound, 1);
    expect(picked.answerCount, 14);
    expect(picked.isAutoPicked, isFalse);
    expect(picked.writeDeadlineAt, DateTime.utc(2026, 11, 12, 10, 0, 35));
  });

  test('exclusive:progress is counts only', () {
    final progressed =
        parseBattleServerEvent(
              'exclusive:progress',
              battleEnvelope('exclusive:progress', 4, {
                'roundNo': 2,
                'participantId': 'p-bot',
                'filled': 2,
                'locked': true,
              }),
            )
            as ExclusiveProgressed;
    expect(progressed.participantId, 'p-bot');
    expect(progressed.progress.filled, 2);
    expect(progressed.progress.isLocked, isTrue);
  });

  test('the reveal keeps the order of the rows and every kind', () {
    final reveal = readExclusiveReveal(exclusiveRevealJson);
    expect(reveal.rows.map((row) => row.kind), [
      ExclusiveRowKind.clash,
      ExclusiveRowKind.exclusive,
      ExclusiveRowKind.burned,
      ExclusiveRowKind.wrong,
      ExclusiveRowKind.readHit,
    ]);
    expect(reveal.rows.first.participantIds, ['p-human', 'p-bot']);
    expect(reveal.rows[1].pointsByParticipant, {'p-human': 2});
    expect(reveal.rows[3].pointsByParticipant, {'p-bot': -1});
    expect(reveal.rows.last.targetId, 'p-third');
    expect(reveal.unsaidNames, ['أوين', 'كاكا']);
    expect(reveal.nextRoundAt, DateTime.utc(2026, 11, 12, 10, 0, 50));
  });

  test(
    'a wrong row without an entity has no name, an unknown kind is kept',
    () {
      final reveal = readExclusiveReveal({
        'rows': [
          {
            'kind': 'WRONG',
            'participantIds': ['p-bot'],
            'points': {'p-bot': -1},
          },
          {
            'kind': 'NEW_KIND',
            'participantIds': <String>[],
            'points': <String, Object?>{},
          },
        ],
      });
      expect(reveal.rows.first.entityName, isNull);
      expect(reveal.rows.last.kind, ExclusiveRowKind.unknown);
      expect(reveal.unsaidNames, isEmpty);
    },
  );

  test('your entries come back as typed, a read has its target', () {
    final entries = readExclusiveEntries([
      for (final json in [
        {'slot': 0, 'kind': 'NAME', 'text': 'ميسي'},
        {'slot': 2, 'kind': 'READ', 'text': 'كاكا', 'targetId': 'p-bot'},
      ])
        JsonObjectReader(json, 'entry'),
    ]);
    expect(entries.first.kind, ExclusiveEntryKind.name);
    expect(entries.last.kind, ExclusiveEntryKind.read);
    expect(entries.last.targetId, 'p-bot');
  });
}
