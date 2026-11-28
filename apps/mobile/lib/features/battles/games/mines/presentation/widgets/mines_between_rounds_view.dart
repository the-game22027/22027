import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/minefield_world.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_result_view.dart';

/// What the mines screen shows between rounds: the last round's reveal, or a
/// loading state until the next round starts.
class MinesBetweenRoundsView extends StatelessWidget {
  const MinesBetweenRoundsView({
    required this.battle,
    required this.lastFinished,
    required this.criteria,
    super.key,
  });

  final BattleState battle;
  final RoundEnded? lastFinished;
  final List<MinesCriterion> criteria;

  @override
  Widget build(BuildContext context) {
    final finished = lastFinished;
    if (finished == null) {
      return BattleScaffold(
        world: const MinefieldWorld(),
        bar: BattleBarOfState(battle: battle),
        body: const Padding(
          padding: EdgeInsetsDirectional.all(MatchSpacing.extraLarge),
          child: LoadingCards(count: 2),
        ),
      );
    }
    final iWon =
        finished.winnerParticipantIds.firstOrNull == battle.youParticipantId;
    return BattleScaffold(
      world: MinefieldWorld(
        mode: iWon ? MinefieldMode.win : MinefieldMode.play,
      ),
      bar: BattleBarOfState(battle: battle),
      body: MinesResultView(
        battle: battle,
        result: finished,
        criteria: criteria,
        isAnotherRoundComing: _isAnotherRoundComing(battle),
      ),
    );
  }
}

/// Whether the current segment has rounds left, by the server's round count.
bool _isAnotherRoundComing(BattleState battle) {
  final segment = battle.segments
      .where((segment) => segment.segmentNo == battle.currentSegmentNo)
      .firstOrNull;
  final roundCount = segment?.roundCount ?? battle.publicConfig['roundCount'];
  return roundCount is num && battle.roundsStartedInSegment < roundCount;
}
