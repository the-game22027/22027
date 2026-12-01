import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_reveal_reader.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_round.dart';
import 'package:the_game/features/battles/games/radar/presentation/actions/radar_actions.dart';
import 'package:the_game/features/battles/games/radar/presentation/views/radar_deal_view.dart';
import 'package:the_game/features/battles/games/radar/presentation/views/radar_hunt_view.dart';
import 'package:the_game/features/battles/games/radar/presentation/views/radar_result_view.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_world.dart';

/// Live screen of `RADAR` (الرادار, `08` §22): the deal, the hunt and the result of each round
/// (artboards `RadarDeal`, `RadarHunt`, `RadarResult`). It shows what the server sent.
class RadarScreen extends ConsumerWidget {
  const RadarScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.read(battleSessionProvider.notifier).radar;
    final rivalName = findRivalPlayer(battle)?.displayName ?? '';
    final round = battle.currentRound;
    if (round is RadarRound && round.phase == RadarPhase.hiding) {
      return RadarDealView(
        key: ValueKey('deal-${round.roundNo}'),
        battle: battle,
        round: round,
        rivalName: rivalName,
        onHide: (cardIndex) async {
          await actions.hideCard(cardIndex);
        },
      );
    }
    if (round is RadarRound) {
      return RadarHuntView(
        key: ValueKey('hunt-${round.roundNo}'),
        battle: battle,
        round: round,
        rivalName: rivalName,
        actions: actions,
      );
    }
    final lastEnded = battle.finishedRounds.lastOrNull;
    final reveal = lastEnded == null ? null : tryReadRadarReveal(lastEnded);
    if (reveal != null) {
      return RadarResultView(battle: battle, reveal: reveal);
    }
    return BattleScaffold(
      world: const RadarWorld(mode: RadarMode.calm),
      bar: BattleBarOfState(battle: battle),
      body: const SizedBox.shrink(),
    );
  }
}
