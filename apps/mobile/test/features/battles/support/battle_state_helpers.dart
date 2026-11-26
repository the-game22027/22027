import 'package:the_game/features/battles/engine/data/parsers/battle_event_parser.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/domain/reducers/battle_reducer.dart';

import '../battle_fixtures.dart';

/// A battle event parsed from its payload, as the socket would deliver it.
BattleServerEvent event(String type, int seq, Map<String, Object?> data) =>
    parseBattleServerEvent(type, battleEnvelope(type, seq, data));

BattleState foundBattle() => createBattleStateFromFound(
  event('battle:found', 1, {
        'gameType': 'BUZZER',
        'mode': 'MATCHMAKING',
        'players': [humanPlayerJson, botPlayerJson],
        'youParticipantId': 'p-human',
        'config': {'roundCount': 2},
        'readyDeadlineAt': '2026-11-12T10:00:10.000Z',
      })
      as BattleFound,
);

BattleState applyAll(BattleState state, List<BattleServerEvent> events) =>
    events.fold(state, applyBattleEvent);
