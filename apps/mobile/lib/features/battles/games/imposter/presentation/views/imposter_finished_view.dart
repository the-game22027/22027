import 'package:flutter/widgets.dart';

import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/room_bar.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_reveal.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_result_view.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_seats.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/spotlight_world.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Between rounds: the last round's result, with a tab for each earlier one. Before the first
/// reveal, the calm table alone.
class ImposterFinishedView extends StatelessWidget {
  const ImposterFinishedView({
    required this.battle,
    required this.roomCode,
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final String? roomCode;
  final ValueChanged<String>? onReportQuestion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reveals = [
      for (final ended in battle.finishedRounds) ?tryReadImposterReveal(ended),
    ];
    if (reveals.isEmpty) {
      return BattleScaffold(
        world: SpotlightWorld(
          mode: SpotlightMode.calm,
          seats: battle.players.length,
        ),
        bar: RoomBar(
          gameName: describeGameGuide(battle.gameType, l10n).name,
          roundLabel: l10n.battleSegmentNumber(battle.currentSegmentNo),
          roomCode: roomCode,
          seats: buildImposterBarSeats(battle, youLabel: l10n.imposterYou),
        ),
        body: const SizedBox.shrink(),
      );
    }
    final last = reveals.last;
    return ImposterResultView(
      battle: battle,
      reveals: reveals,
      roomCode: roomCode,
      // The last round of the segment has no next one, even before `segment:end` arrives.
      isSegmentOver: battle.segments
          .where((segment) => segment.segmentNo == battle.currentSegmentNo)
          .any(
            (segment) =>
                segment.results != null || last.roundNo >= segment.roundCount,
          ),
      onReportQuestion: onReportQuestion,
    );
  }
}
