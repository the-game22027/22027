import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

String meenParticipantName(
  BattleState battle,
  String participantId,
  String youLabel,
) {
  if (participantId == battle.youParticipantId) return youLabel;
  for (final player in battle.players) {
    if (player.participantId == participantId) return player.displayName;
  }
  return participantId;
}

String meenInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((s) => s.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '؟';
  if (parts.length >= 2) {
    return '${_firstChar(parts[0])}${_firstChar(parts[1])}';
  }
  final chars = parts.first.runes.take(2).toList();
  return String.fromCharCodes(chars);
}

String _firstChar(String word) => String.fromCharCode(word.runes.first);

List<BattlePlayer> meenOrderedPlayers(BattleState battle) {
  final sorted = [...battle.players]..sort((a, b) => a.seat.compareTo(b.seat));
  final me = sorted.where((p) => p.participantId == battle.youParticipantId);
  final others = sorted.where(
    (p) => p.participantId != battle.youParticipantId,
  );
  return [...me, ...others];
}

List<RoomBarSeat> buildMeenRoomBarSeats(
  BattleState battle, {
  required String youLabel,
  WhoHoldsRound? round,
  String? focusedId,
  bool showReadyTicks = false,
  Map<String, int>? overrideScores,
}) => [
  for (final player in meenOrderedPlayers(battle))
    RoomBarSeat(
      initials: meenInitials(player.displayName),
      avatarUrl: player.avatarUrl,
      name: player.participantId == battle.youParticipantId
          ? youLabel
          : player.displayName,
      score:
          overrideScores?[player.participantId] ??
          round?.seatOf(player.participantId).count ??
          battle.scores[player.participantId] ??
          0,
      isMe: player.participantId == battle.youParticipantId,
      hasTick:
          showReadyTicks &&
          round != null &&
          (round.seatOf(player.participantId).state ==
                  WhoHoldsSeatState.ready ||
              round.seatOf(player.participantId).state ==
                  WhoHoldsSeatState.onTable),
      isLit: focusedId != null && player.participantId == focusedId,
    ),
];

String meenTileLabel(WhoHoldsTileAxis axis, AppLocalizations l10n) =>
    switch (axis) {
      WhoHoldsTileAxis.nation => l10n.whoHoldsTileNation,
      WhoHoldsTileAxis.position => l10n.whoHoldsTilePosition,
      WhoHoldsTileAxis.born => l10n.whoHoldsTileBorn,
      WhoHoldsTileAxis.ucl => l10n.whoHoldsTileUcl,
      WhoHoldsTileAxis.worldCup => l10n.whoHoldsTileWorldCup,
      WhoHoldsTileAxis.ballonDor => l10n.whoHoldsTileBallonDor,
      WhoHoldsTileAxis.hiddenCondition => l10n.whoHoldsTileHiddenCondition,
      WhoHoldsTileAxis.unknown => '',
    };
