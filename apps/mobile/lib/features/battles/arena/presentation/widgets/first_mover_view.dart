import 'package:flutter/material.dart';

import 'package:the_game/features/battles/arena/presentation/widgets/game_card_world.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/rps_pick_body.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/rps_result_body.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Rock-paper-scissors before round 1 of every game that needs a first mover (`08` §9.1,
/// artboards `GridRps` and `GridRpsResult`), over the game's own world. The server opens each
/// attempt, reveals it, and starts round 1; this view only shows where the duel is.
class FirstMoverView extends StatelessWidget {
  const FirstMoverView({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final duel = battle.firstMoverDuel;
    final deadline = duel?.pickDeadlineAt;
    final rivalName = findRivalPlayer(battle)?.displayName ?? '';
    final lastResult = duel?.results.lastOrNull;
    return BattleScaffold(
      world: buildLivingWorldOfGame(battle.gameType),
      bar: BattleBarOfState(battle: battle, roundLabel: l10n.rpsTitle),
      body: SafeArea(
        top: false,
        child: switch ((duel, deadline, lastResult)) {
          (final duel?, final deadline?, _) => RpsPickBody(
            duel: duel,
            deadline: deadline,
            rivalName: rivalName,
          ),
          (_, _, final result?) => RpsResultBody(
            result: result,
            myParticipantId: battle.youParticipantId,
            rivalName: rivalName,
          ),
          // Before the first attempt arrives: the world and the bar alone.
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}
