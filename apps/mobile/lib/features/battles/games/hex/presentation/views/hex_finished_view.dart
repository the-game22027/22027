import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_reveal.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_field_world.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_result_view.dart';

/// Between boards: the last board's result. Before the first reveal (or without the board's
/// letters), the calm pitch alone.
class HexFinishedView extends StatelessWidget {
  const HexFinishedView({
    required this.battle,
    required this.lastBoard,
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final HexRound? lastBoard;
  final ValueChanged<String>? onReportQuestion;

  @override
  Widget build(BuildContext context) {
    final reveal = [
      for (final ended in battle.finishedRounds) ?tryReadHexReveal(ended),
    ].lastOrNull;
    final board = lastBoard;
    if (reveal == null || board == null || board.roundNo != reveal.roundNo) {
      return BattleScaffold(
        world: const HexFieldWorld(mode: HexFieldMode.calm),
        bar: BattleBarOfState(battle: battle),
        body: const SizedBox.shrink(),
      );
    }
    return HexResultView(
      battle: battle,
      reveal: reveal,
      lastBoard: board,
      // The last board of the segment has no next one, even before `segment:end` arrives.
      isSegmentOver: battle.segments
          .where((segment) => segment.segmentNo == battle.currentSegmentNo)
          .any(
            (segment) =>
                segment.results != null || reveal.roundNo >= segment.roundCount,
          ),
      onReportQuestion: onReportQuestion,
    );
  }
}
