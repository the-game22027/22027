import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_header.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';

/// What one game gives the engine to read its JSON (ADR-0028): its `round:start`, its own
/// events by name, and its round in a `battle:snapshot`. Listed in `games/game_registry.dart`.
class GameModule {
  const GameModule({
    required this.gameType,
    required this.eventNames,
    required this.parseRoundStart,
    required this.parseEvent,
    required this.readSnapshotRound,
  });

  final GameType gameType;

  /// The game's own events, for example `imposter:turn`.
  final Set<String> eventNames;
  final GameRoundStarted Function(
    BattleEventHeader header,
    JsonObjectReader data,
  )
  parseRoundStart;
  final GameRoundEvent Function(
    String eventName,
    BattleEventHeader header,
    JsonObjectReader data,
  )
  parseEvent;

  /// [previous] is the round before the snapshot, for what the snapshot does not repeat.
  final CurrentRound? Function(
    JsonObjectReader round,
    CurrentRound? previous,
    RoundContext context,
  )
  readSnapshotRound;
}
