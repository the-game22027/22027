import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_reveal.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_hall_world.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_result_view.dart';
import 'package:the_game/features/battles/games/auction/presentation/widgets/auction_settings.dart';

/// Between rounds: the last round's result. Before the first reveal (or without the round's
/// list titles), the calm hall alone.
class AuctionFinishedView extends StatelessWidget {
  const AuctionFinishedView({
    required this.battle,
    required this.lastRound,
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final AuctionRound? lastRound;
  final ValueChanged<String>? onReportQuestion;

  @override
  Widget build(BuildContext context) {
    final ended = battle.finishedRounds.lastOrNull;
    final reveal = ended == null ? null : tryReadAuctionReveal(ended);
    final round = lastRound;
    if (ended == null ||
        reveal == null ||
        round == null ||
        round.roundNo != reveal.roundNo) {
      return BattleScaffold(
        world: const AuctionHallWorld(mode: AuctionHallMode.pick),
        bar: BattleBarOfState(battle: battle),
        body: const SizedBox.shrink(),
      );
    }
    final target = AuctionSettings(battle.publicConfig).targetScore;
    return AuctionResultView(
      battle: battle,
      reveal: reveal,
      listTitle:
          round.lists[reveal.listIndex.clamp(0, round.lists.length - 1)].title,
      pointsForYou: ended.pointsByParticipant[battle.youParticipantId] ?? 0,
      isBattleOver:
          battle.isFinished ||
          (target != null &&
              battle.scores.values.any((score) => score >= target)),
      onReportQuestion: onReportQuestion,
    );
  }
}
