import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_reveal_reader.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';
import 'package:the_game/features/battles/games/forged/presentation/actions/forged_actions.dart';
import 'package:the_game/features/battles/games/forged/presentation/views/forged_forge_view.dart';
import 'package:the_game/features/battles/games/forged/presentation/views/forged_investigate_view.dart';
import 'package:the_game/features/battles/games/forged/presentation/views/forged_reveal_view.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live screen of `FORGED` (مضروبة, `08` §26): forge the card going to your rival, investigate
/// the one forged for you, then the reveal (artboards `ForgedForge`, `ForgedRejected`,
/// `ForgedInvestigate`, `ForgedLens`, `ForgedCaught`, `ForgedFooled`). It shows what the server
/// sent; until a phase's card arrives, the last reveal stays.
class ForgedScreen extends ConsumerWidget {
  const ForgedScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.read(battleSessionProvider.notifier).forged;
    final rival = findRivalPlayer(battle);
    final rivalName = rival?.displayName ?? '';
    final round = battle.currentRound;
    if (round is ForgedRound) {
      final forgeCard = round.forgeCard;
      final investigateCard = round.investigateCard;
      if (round.phase == ForgedPhase.forge && forgeCard != null) {
        return ForgedForgeView(
          key: ValueKey('forge-${round.roundNo}'),
          battle: battle,
          round: round,
          card: forgeCard,
          rivalName: rivalName,
          actions: actions,
        );
      }
      if (round.phase == ForgedPhase.investigate && investigateCard != null) {
        return ForgedInvestigateView(
          key: ValueKey('investigate-${round.roundNo}'),
          battle: battle,
          round: round,
          card: investigateCard,
          rivalName: rivalName,
          actions: actions,
        );
      }
    }
    final lastEnded = battle.finishedRounds.lastOrNull;
    final reveal = lastEnded == null ? null : tryReadForgedReveal(lastEnded);
    final mine = reveal?.cardInvestigatedBy(battle.youParticipantId);
    if (reveal != null && mine != null) {
      return ForgedRevealView(
        battle: battle,
        mine: mine,
        theirs: reveal.cardInvestigatedBy(rival?.participantId ?? ''),
        rivalName: rivalName,
      );
    }
    return BattleScaffold(
      world: ForgedWorld(
        mode: ForgedMode.calm,
        stampText: AppLocalizations.of(context).playForgedName,
      ),
      bar: BattleBarOfState(battle: battle),
      body: const SizedBox.shrink(),
    );
  }
}
