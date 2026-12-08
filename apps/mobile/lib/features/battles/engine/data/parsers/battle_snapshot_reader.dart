/// `battle:snapshot` as a whole battle state (`WEBSOCKET.md` §6): it replaces the live state.
library;

import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_readers.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/rock_paper_scissors.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/game_registry.dart';

/// Replaces the live part of [state] with a `battle:snapshot` (the `battle:resync` ack).
/// A snapshot does not name the viewer's seat: for a resumed battle, [viewerUserId] finds
/// it among the players. Throws [FormatException] when the snapshot breaks the contract.
BattleState applyBattleSnapshot(
  BattleState state,
  Object? snapshotJson, {
  String? viewerUserId,
}) {
  final snapshot = JsonObjectReader(snapshotJson, 'battle:snapshot');
  final roundJson = snapshot.readOptionalObject('currentRound');
  final scores = readParticipantScores(snapshot.readObjectList('scores'));
  final status = snapshot.readString('status');
  final players = readBattlePlayers(snapshot.readObjectList('players'));
  final firstMover = snapshot.readOptionalObject('firstMover');
  final youParticipantId = state.youParticipantId.isNotEmpty
      ? state.youParticipantId
      : players
                .where((player) => player.userId == viewerUserId)
                .firstOrNull
                ?.participantId ??
            '';

  return BattleState(
    battleId: state.battleId,
    gameType: findGameTypeByCode(snapshot.readString('gameType')),
    isRoomBattle: snapshot.readOptionalString('mode') == 'ROOM',
    players: players,
    youParticipantId: youParticipantId,
    publicConfig: snapshot.json.containsKey('config')
        ? snapshot.readObject('config').json
        : state.publicConfig,
    segments: snapshot.json.containsKey('segments')
        ? readBattleSegments(snapshot)
        : state.segments,
    currentSegmentNo:
        snapshot.readOptionalInt('segmentNo') ?? state.currentSegmentNo,
    // A snapshot does not count the segment's rounds: keep this device's count in the same
    // segment, otherwise a round in play means one has started.
    roundsStartedInSegment:
        (snapshot.readOptionalInt('segmentNo') ?? state.currentSegmentNo) ==
                state.currentSegmentNo &&
            state.roundsStartedInSegment > 0
        ? state.roundsStartedInSegment
        : (roundJson == null ? 0 : 1),
    phase: switch (status) {
      'WAITING_READY' => BattlePhase.waitingReady,
      'PICKING_FIRST' => BattlePhase.pickingFirst,
      'IN_PROGRESS' => BattlePhase.inProgress,
      // The completion details came (or will come) with battle:completed.
      _ =>
        state.phase == BattlePhase.cancelled
            ? BattlePhase.cancelled
            : BattlePhase.completed,
    },
    readyDeadlineAt: state.readyDeadlineAt,
    hold: switch (snapshot.readOptionalObject('hold')) {
      final hold? => readBattleHold(hold),
      null => null,
    },
    firstMoverDuel:
        firstMover == null || !firstMover.json.containsKey('attempt')
        ? null
        : _readSnapshotDuel(firstMover),
    firstMoverParticipantId: firstMover?.readOptionalString('participantId'),
    currentRound: roundJson == null
        ? null
        : _readSnapshotRound(
            roundJson,
            state.currentRound,
            findGameTypeByCode(snapshot.readString('gameType')),
            RoundContext(
              youParticipantId: youParticipantId,
              participantIds: [
                for (final player in players) player.participantId,
              ],
              activeParticipantIds: [
                for (final player in players)
                  if (!player.hasForfeited) player.participantId,
              ],
            ),
          ),
    scores: {for (final score in scores) score.participantId: score.score},
    // Past rounds keep the details the app saw; the snapshot only lists winners.
    finishedRounds: state.finishedRounds,
    disconnectedUntil: state.disconnectedUntil,
    cancellationReason: state.cancellationReason,
    completion: state.completion,
    lastSeq: snapshot.readInt('seq'),
  );
}

FirstMoverDuel _readSnapshotDuel(JsonObjectReader duel) => FirstMoverDuel(
  attempt: duel.readInt('attempt'),
  pickDeadlineAt: duel.readOptionalTimestamp('pickDeadlineAt'),
  hasPicked: duel.readBool('youPicked'),
  results: [
    for (final attempt in duel.readObjectList('attempts'))
      RockPaperScissorsAttemptResult(
        attempt: attempt.readInt('attempt'),
        picks: readRockPaperScissorsPicks(attempt.readObjectList('picks')),
        winnerId: attempt.readOptionalString('winnerId'),
      ),
  ],
);

CurrentRound? _readSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  GameType gameType,
  RoundContext context,
) {
  final module = findGameModuleForType(gameType);
  if (module != null) return module.readSnapshotRound(round, previous, context);
  return null;
}
