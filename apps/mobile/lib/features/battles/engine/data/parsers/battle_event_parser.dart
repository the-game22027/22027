/// Server → client events of the `/battles` namespace (`WEBSOCKET.md` §2, §4), parsed from
/// their envelope. Battle-level events here; each game's events by its module (ADR-0028).
library;

import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_readers.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_hold_event.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/games/game_registry.dart';
import 'package:the_game/features/battles/lobby/data/parsers/lobby_event_parser.dart';

/// Parses one server event. [eventName] is the Socket.IO event; the envelope repeats it in
/// `type`. Throws [FormatException] when a known event breaks the contract.
BattleServerEvent parseBattleServerEvent(String eventName, Object? payload) {
  final envelope = JsonObjectReader(payload, eventName);
  final serverTime = envelope.readTimestamp('serverTime');
  final data = envelope.readObject('data');
  final lobbyEvent = parseLobbyEvent(eventName, serverTime, envelope, data);
  if (lobbyEvent != null) return lobbyEvent;

  switch (eventName) {
    case 'error':
      return BattleServerError(
        serverTime: serverTime,
        code: data.readString('code'),
        message: data.readOptionalString('message') ?? '',
      );
  }

  // Every other event belongs to a battle.
  final id = envelope.readString('battleId');
  final sequence = envelope.readInt('seq');
  final header = BattleEventHeader(
    serverTime: serverTime,
    battleId: id,
    seq: sequence,
  );
  final module = eventName == 'round:start'
      ? findGameModuleForType(findGameTypeByCode(data.readString('gameType')))
      : findGameModuleForEvent(eventName);
  if (module != null) {
    return eventName == 'round:start'
        ? module.parseRoundStart(header, data)
        : module.parseEvent(eventName, header, data);
  }
  switch (eventName) {
    case 'battle:found':
      return BattleFound(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        gameType: findGameTypeByCode(data.readString('gameType')),
        isRoomBattle: data.readOptionalString('mode') == 'ROOM',
        players: readPlayersOfEventData(data),
        youParticipantId: data.readString('youParticipantId'),
        publicConfig: data.readObject('config').json,
        readyDeadlineAt: data.readTimestamp('readyDeadlineAt'),
        segments: readBattleSegments(data),
      );
    case 'segment:start':
      return SegmentStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        segmentNo: data.readInt('segmentNo'),
        gameType: findGameTypeByCode(data.readString('gameType')),
        roundCount: data.readInt('roundCount'),
        firstRoundNo: data.readInt('firstRoundNo'),
        publicConfig: data.readObject('config').json,
      );
    case 'segment:end':
      return SegmentEnded(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        segmentNo: data.readInt('segmentNo'),
        results: readSegmentResults(data.readObjectList('results')),
      );
    case 'battle:cancelled':
      return BattleCancelled(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        reason: data.readString('reason'),
      );
    case 'battle:started':
      return BattleStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        startedAt: data.readTimestamp('startedAt'),
        players: readPlayersOfEventData(data),
      );
    case 'battle:hold':
      return BattleHeld(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        hold: readBattleHold(data),
      );
    case 'battle:rps-start':
      return RockPaperScissorsStarted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        attempt: data.readInt('attempt'),
        pickDeadlineAt: data.readTimestamp('pickDeadlineAt'),
      );
    case 'battle:rps-result':
      return RockPaperScissorsResult(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        attempt: data.readInt('attempt'),
        picks: readRockPaperScissorsPicks(data.readObjectList('picks')),
        winnerId: data.readOptionalString('winnerId'),
        decidedBy: data.readOptionalString('decidedBy'),
      );
    case 'round:result':
      return RoundEnded(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        roundNo: data.readInt('roundNo'),
        questionId: data.readString('questionId'),
        winnerParticipantIds: data.readStringList('winnerParticipantIds'),
        reveal: data.readObject('reveal').json,
        pointsByParticipant: {
          for (final points in data.readObjectList('points'))
            points.readString('participantId'): points.readInt('points'),
        },
        scores: readParticipantScores(data.readObjectList('scores')),
      );
    case 'player:disconnected':
      return PlayerDisconnected(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        participantId: data.readString('participantId'),
        graceUntil: data.readTimestamp('graceUntil'),
      );
    case 'player:reconnected':
      return PlayerReconnected(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        participantId: data.readString('participantId'),
      );
    case 'player:forfeited':
      return PlayerForfeited(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        participantId: data.readString('participantId'),
        reason: data.readString('reason'),
      );
    case 'battle:completed':
      final you = data.readOptionalObject('you');
      return BattleCompleted(
        serverTime: serverTime,
        battleId: id,
        seq: sequence,
        endReason: data.readString('endReason'),
        yourPlacement: you?.readOptionalInt('placement'),
        yourOutcome: switch (you?.readOptionalString('outcome')) {
          'WIN' => BattleOutcome.win,
          'LOSS' => BattleOutcome.loss,
          'DRAW' => BattleOutcome.draw,
          null => null,
          _ => BattleOutcome.unknown,
        },
        yourScore: you?.readOptionalInt('score'),
        yourPoints: you?.readOptionalInt('points'),
        placements: [
          for (final placement in data.readObjectList('placements'))
            ParticipantPlacement(
              participantId: placement.readString('participantId'),
              placement: placement.readInt('placement'),
              score: placement.readInt('score'),
            ),
        ],
        arePointsPending: data.readBool('pointsPending'),
      );
    default:
      return UnknownBattleEvent(
        serverTime: serverTime,
        type: eventName,
        battleId: id,
        seq: sequence,
      );
  }
}
