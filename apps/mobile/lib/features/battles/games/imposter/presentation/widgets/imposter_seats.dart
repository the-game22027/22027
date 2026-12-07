import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/room_bar.dart';

/// The room's players with me first, then the others by seat: the `RoomBar` order and the seats
/// around the `Spotlight` table (me at the bottom).
List<BattlePlayer> listImposterTable(BattleState battle) {
  final others = [
    for (final player in battle.players)
      if (player.participantId != battle.youParticipantId) player,
  ]..sort((a, b) => a.seat.compareTo(b.seat));
  final me = findMyPlayer(battle);
  return [?me, ...others];
}

/// Where [participantId] sits at the table, 0 = me; -1 when nobody is in focus.
int findImposterSeat(BattleState battle, String? participantId) =>
    participantId == null
    ? -1
    : listImposterTable(
        battle,
      ).indexWhere((player) => player.participantId == participantId);

/// The display name of [participantId], [youLabel] for me.
String findImposterName(
  BattleState battle,
  String participantId,
  String youLabel,
) => participantId == battle.youParticipantId
    ? youLabel
    : battle.findPlayer(participantId)?.displayName ?? '';

/// The `RoomBar` seats: [litId] rings who has the floor, [tickIds] marks who voted.
List<RoomBarSeat> buildImposterBarSeats(
  BattleState battle, {
  required String youLabel,
  String? litId,
  Iterable<String> tickIds = const [],
}) => [
  for (final player in listImposterTable(battle))
    RoomBarSeat(
      initials: findInitialsOfName(player.displayName).replaceAll(' ', ''),
      avatarUrl: player.avatarUrl,
      name: player.participantId == battle.youParticipantId
          ? youLabel
          : player.displayName,
      score: battle.scores[player.participantId] ?? 0,
      isMe: player.participantId == battle.youParticipantId,
      hasTick: tickIds.contains(player.participantId),
      isLit: player.participantId == litId,
    ),
];
