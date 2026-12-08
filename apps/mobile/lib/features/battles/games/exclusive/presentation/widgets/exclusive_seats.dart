import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';
import 'package:the_game/features/battles/games/exclusive/presentation/widgets/exclusive_config.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The players of the room with me first, then the others by seat (the `RoomBar` order).
List<BattlePlayer> listPlayersWithMeFirst(BattleState battle) {
  final others = [
    for (final player in battle.players)
      if (player.participantId != battle.youParticipantId) player,
  ]..sort((a, b) => a.seat.compareTo(b.seat));
  final me = findMyPlayer(battle);
  return [?me, ...others];
}

/// The display name of [participantId], [youLabel] for me.
String findNameOfParticipant(
  BattleState battle,
  String participantId,
  String youLabel,
) {
  if (participantId == battle.youParticipantId) return youLabel;
  return battle.findPlayer(participantId)?.displayName ?? '';
}

/// The seats of the `RoomBar`. A tick marks a player who handed in; [scores] replaces the
/// battle's scores while a reveal is still being played, and [litParticipantIds] rings the
/// players of the row on stage.
List<RoomBarSeat> buildRoomBarSeats(
  BattleState battle, {
  required String youLabel,
  ExclusiveRound? round,
  Map<String, int>? scores,
  Set<String> litParticipantIds = const {},
}) => [
  for (final player in listPlayersWithMeFirst(battle))
    RoomBarSeat(
      initials: findInitialsOfName(player.displayName).replaceAll(' ', ''),
      avatarUrl: player.avatarUrl,
      name: player.participantId == battle.youParticipantId
          ? youLabel
          : player.displayName,
      score: (scores ?? battle.scores)[player.participantId] ?? 0,
      isMe: player.participantId == battle.youParticipantId,
      hasTick: round?.progressOf(player.participantId).isLocked ?? false,
      isLit: litParticipantIds.contains(player.participantId),
    ),
];

/// «جولة 2 من 5»: the total comes from the battle's public rules when the server sent it.
String describeExclusiveRound(
  BattleState battle,
  int roundNo,
  AppLocalizations l10n,
) {
  final total = readExclusiveCount(battle.publicConfig, 'roundCount');
  return total == null
      ? l10n.battleRoundNumber(roundNo)
      : l10n.exclusiveRoundOf(roundNo, total);
}
