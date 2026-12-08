/// Where the pause between rounds starts and ends (`08` §2.5): pure.
library;

import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_hold_event.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_lifecycle_events.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_server_event.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';

/// `battle:hold` sets the hold; whatever starts the next step (a round, a segment, a
/// rock-paper-scissors attempt) or ends the battle clears it.
BattleState applyHoldOf(BattleState state, BattleServerEvent event) =>
    switch (event) {
      BattleHeld(:final hold) => state.copyWith(hold: () => hold),
      GameRoundStarted() ||
      SegmentStarted() ||
      RockPaperScissorsStarted() ||
      BattleCompleted() ||
      BattleCancelled() => state.copyWith(hold: () => null),
      _ => state,
    };
