/// The room codes of the contract (API §5) as domain values and back.
library;

import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';

RoomStatus findRoomStatusByCode(String code) => switch (code) {
  'LOBBY' => RoomStatus.lobby,
  'IN_BATTLE' => RoomStatus.inBattle,
  'CLOSED' => RoomStatus.closed,
  _ => RoomStatus.unknown,
};

RoomDifficultyLevel findRoomDifficultyLevelByCode(String code) =>
    switch (code) {
      'EASY' => RoomDifficultyLevel.easy,
      'MEDIUM' => RoomDifficultyLevel.medium,
      'HARD' => RoomDifficultyLevel.hard,
      _ => RoomDifficultyLevel.mixed,
    };

String convertRoomDifficultyLevelToCode(RoomDifficultyLevel level) =>
    switch (level) {
      RoomDifficultyLevel.mixed => 'MIXED',
      RoomDifficultyLevel.easy => 'EASY',
      RoomDifficultyLevel.medium => 'MEDIUM',
      RoomDifficultyLevel.hard => 'HARD',
    };
