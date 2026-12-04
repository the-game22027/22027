import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_draft.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_limits.dart';

const _user = PublicUser(id: 'u-1', displayName: 'Alice');

List<int> _rounds(RoomDraft draft) => [
  for (final segment in draft.segments) segment.roundCount,
];

void main() {
  test('the starter draft plays the official rounds of three games', () {
    final draft = RoomDraft.starter();
    expect(draft.segments.map((segment) => segment.gameType), [
      GameType.buzzer,
      GameType.vault,
      GameType.grid,
    ]);
    expect(_rounds(draft), [5, 5, 3]);
    expect(draft.totalRounds, 13);
    expect(draft.length, RoomLength.normal);
  });

  test('short is half the rounds and long is double, never below one', () {
    final draft = RoomDraft.starter();
    expect(_rounds(draft.withLength(RoomLength.short)), [3, 3, 2]);
    expect(_rounds(draft.withLength(RoomLength.long)), [10, 10, 6]);
  });

  test('a stepper stays between one round and double the official count', () {
    var draft = RoomDraft.starter();
    for (var step = 0; step < 3; step++) {
      draft = draft.withRoundsChanged(2, -1);
    }
    expect(_rounds(draft)[2], 1);
    for (var step = 0; step < 6; step++) {
      draft = draft.withRoundsChanged(2, 1);
    }
    expect(_rounds(draft)[2], 6);
    expect(draft.length, RoomLength.custom);
  });

  test('no more than five games, and a game can repeat', () {
    var draft = RoomDraft.starter().withGameAdded(GameType.buzzer);
    draft = draft.withGameAdded(GameType.grid);
    expect(draft.isFull, isTrue);
    expect(draft.withGameAdded(GameType.mines).segments, hasLength(5));
    expect(draft.segments[3].gameType, GameType.buzzer);
  });

  test('topics are limited and General is no topic at all', () {
    var draft = RoomDraft.starter();
    for (final slug in ['a', 'b', 'c', 'd', 'e', 'f']) {
      draft = draft.withTopicToggled(slug);
    }
    expect(draft.topics, ['a', 'b', 'c', 'd', 'e']);
    expect(draft.withTopicToggled('a').topics, ['b', 'c', 'd', 'e']);
    expect(draft.withGeneralTopic().topics, isEmpty);
  });

  test(
    'the estimate follows the rounds and the rough seconds of each game',
    () {
      // 5 buzzer rounds of 40 s, 5 vaults of 60 s, 3 grids of 120 s: 860 s.
      expect(RoomDraft.starter().estimatedMinutes, 14);
    },
  );

  test(
    'a room becomes a custom draft with its own games, topics and level',
    () {
      final room = BattleRoom(
        id: 'r-1',
        code: 'K7M2QX',
        inviteUrl: '',
        status: RoomStatus.lobby,
        host: _user,
        members: const [],
        maxPlayers: maxRoomSegments,
        gameType: GameType.grid,
        expiresAt: DateTime.utc(2026),
        createdAt: DateTime.utc(2026),
        difficultyLevel: RoomDifficultyLevel.hard,
        segments: const [RoomSegment(gameType: GameType.grid, roundCount: 2)],
        topics: const ['la-liga'],
      );
      final draft = RoomDraft.fromRoom(room);
      expect(_rounds(draft), [2]);
      expect(draft.topics, ['la-liga']);
      expect(draft.level, RoomDifficultyLevel.hard);
      expect(draft.length, RoomLength.custom);
    },
  );

  test('playsAlone game deselects others, and another game replaces it', () {
    final full = RoomDraft.starter()
        .withGameAdded(GameType.buzzer)
        .withGameAdded(GameType.grid);
    expect(full.isFull, isTrue);

    final alone = full.withGameAdded(GameType.whoHolds);
    expect(alone.segments, hasLength(1));
    expect(alone.segments.single.gameType, GameType.whoHolds);
    expect(alone.segments.single.roundCount, 1);
    expect(alone.withLength(RoomLength.long).segments.single.roundCount, 1);
    expect(alone.withRoundsChanged(0, 3).segments.single.roundCount, 1);

    final replaced = alone.withGameAdded(GameType.vault);
    expect(replaced.segments, hasLength(1));
    expect(replaced.segments.single.gameType, GameType.vault);
    expect(replaced.segments.single.roundCount, 5);
  });
}
