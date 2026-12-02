import 'package:flutter/widgets.dart';

import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_reveal.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_result_view.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/rally_pitch_world.dart';

/// Between rallies: the last rally's result, with a tab for each earlier one. Before the first
/// reveal, the calm pitch alone.
class OneTwoFinishedView extends StatelessWidget {
  const OneTwoFinishedView({
    required this.battle,
    required this.reveals,
    this.missedEntityByRound = const {},
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final List<OneTwoReveal> reveals;
  final Map<int, EntityRef> missedEntityByRound;
  final ValueChanged<String>? onReportQuestion;

  @override
  Widget build(BuildContext context) {
    if (reveals.isEmpty) {
      return BattleScaffold(
        world: const RallyPitchWorld(mode: RallyMode.calm),
        bar: BattleBarOfState(battle: battle),
        body: const SizedBox.shrink(),
      );
    }
    final isSegmentOver = battle.segments
        .where((segment) => segment.segmentNo == battle.currentSegmentNo)
        .any((segment) => segment.results != null);
    return OneTwoResultView(
      battle: battle,
      reveals: reveals,
      isSegmentOver: isSegmentOver,
      missedEntityByRound: missedEntityByRound,
      onReportQuestion: onReportQuestion,
    );
  }
}
