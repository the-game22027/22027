import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_reveal.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_round_reveal_view.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_segment_result_view.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_world.dart';

/// Between threads: the last thread's reveal, or the segment's result once the server ended
/// the segment (`segment:end`). Before the first reveal, the calm thread alone.
class ThreadFinishedView extends StatelessWidget {
  const ThreadFinishedView({
    required this.battle,
    this.jumpedFromRoomByRound = const {},
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final Map<int, int> jumpedFromRoomByRound;
  final ValueChanged<String>? onReportQuestion;

  @override
  Widget build(BuildContext context) {
    final reveals = [
      for (final ended in battle.finishedRounds) ?tryReadThreadReveal(ended),
    ];
    if (reveals.isEmpty) {
      return BattleScaffold(
        world: const ThreadWorld(mode: ThreadMode.calm),
        bar: BattleBarOfState(battle: battle),
        body: const SizedBox.shrink(),
      );
    }
    final results = battle.segments
        .where((segment) => segment.segmentNo == battle.currentSegmentNo)
        .firstOrNull
        ?.results;
    if (results != null) {
      return ThreadSegmentResultView(
        battle: battle,
        reveals: reveals,
        results: results,
        jumpedFromRoomByRound: jumpedFromRoomByRound,
        onReportQuestion: onReportQuestion,
      );
    }
    return ThreadRoundRevealView(
      battle: battle,
      reveal: reveals.last,
      jumpedFromRoom: jumpedFromRoomByRound[reveals.last.roundNo],
    );
  }
}
