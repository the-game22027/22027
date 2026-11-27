import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Holds a game's place in a live battle until its screen is built (screens-plan phase 2): the
/// battle runs on the server either way, and the bar shows its score.
class GameScreenComingSoon extends StatelessWidget {
  const GameScreenComingSoon({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BattleScaffold(
      world: const PitchWorld(presence: WorldPresence.faint),
      bar: BattleBarOfState(battle: battle),
      body: Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(MatchSpacing.extraLarge),
          child: SolidCard(
            child: Text(
              l10n.battleGameComingSoon(
                describeGameGuide(battle.gameType, l10n).name,
              ),
              style: context.matchText.body,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
