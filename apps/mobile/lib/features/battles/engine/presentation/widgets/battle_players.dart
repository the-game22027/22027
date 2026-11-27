/// Who is who in a battle, for the screens.
library;

import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';

BattlePlayer? findMyPlayer(BattleState battle) =>
    battle.findPlayer(battle.youParticipantId);

/// The other player of a duel; in a room, the first other player.
BattlePlayer? findRivalPlayer(BattleState battle) => battle.players
    .where((player) => player.participantId != battle.youParticipantId)
    .firstOrNull;

/// Up to two letters for an avatar: the first letter of the first two words.
String findInitialsOfName(String name) {
  final words = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty);
  return words.take(2).map((word) => word.characters.first).join(' ');
}

extension on String {
  Iterable<String> get characters => runes.map(String.fromCharCode);
}
