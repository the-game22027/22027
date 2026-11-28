import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/dressing_room_world.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_event_feed.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_match_header.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_card.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_slot_node.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_reveal_reader.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_round_reveal_card.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_segment_result_view.dart';

/// Post-round reveal (`LineupReveal`) and multi-round segment summary (`LineupResult`).
class LineupFinishedRoundView extends StatelessWidget {
  const LineupFinishedRoundView({
    required this.battle,
    required this.memories,
    required this.scoring,
    required this.forceSegmentResult,
    required this.onOpenSegmentResult,
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final Map<int, LineupRoundMemory> memories;
  final LineupScoringConfig scoring;
  final bool forceSegmentResult;
  final VoidCallback onOpenSegmentResult;
  final ValueChanged<String>? onReportQuestion;

  @override
  Widget build(BuildContext context) {
    final youId = battle.youParticipantId;
    final rival = findRivalPlayer(battle);
    final rivalName = rival?.displayName ?? '';
    final revealedRounds = [
      for (final ended in battle.finishedRounds)
        ?tryReadLineupReveal(
          ended: ended,
          youId: youId,
          rivalId: rival?.participantId,
          memory: memories[ended.roundNo],
        ),
    ];
    if (revealedRounds.isEmpty) {
      return BattleScaffold(
        world: const DressingRoomWorld(mode: DressingRoomMode.calm),
        bar: BattleBarOfState(battle: battle),
        body: const SizedBox.shrink(),
      );
    }
    final latest = revealedRounds.last;
    final segmentRoundCount = battle.segments
        .where((s) => s.segmentNo == battle.currentSegmentNo)
        .map((s) => s.roundCount)
        .firstOrNull;
    final allSegmentRoundsDone =
        segmentRoundCount != null &&
        revealedRounds.length >= segmentRoundCount &&
        revealedRounds.length > 1;
    final mineCount = latest.slots
        .where((s) => s.owner == LineupSlotOwner.me)
        .length;
    final rivalCount = latest.slots
        .where((s) => s.owner == LineupSlotOwner.rival)
        .length;
    final worldMode = latest.mePoints > latest.rivalPoints
        ? DressingRoomMode.win
        : latest.mePoints < latest.rivalPoints
        ? DressingRoomMode.lose
        : DressingRoomMode.calm;

    if (forceSegmentResult || allSegmentRoundsDone) {
      return BattleScaffold(
        world: DressingRoomWorld(
          mode: worldMode,
          mine: mineCount,
          rival: rivalCount,
        ),
        bar: BattleBarOfState(battle: battle),
        body: LineupSegmentResultView(
          rounds: revealedRounds,
          youId: youId,
          rivalName: rivalName,
          accuseRightPoints: scoring.accuseRight,
          onReportQuestion: onReportQuestion,
        ),
      );
    }
    return BattleScaffold(
      world: DressingRoomWorld(
        mode: worldMode,
        mine: mineCount,
        rival: rivalCount,
      ),
      bar: BattleBarOfState(battle: battle),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.small,
          MatchSpacing.screenGutter,
          MatchSpacing.large,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (latest.title.isNotEmpty) ...[
              LineupMatchHeader(title: latest.title, isDone: true),
              const SizedBox(height: MatchSpacing.small),
            ],
            LineupPitchCard(
              slots: [
                for (final slot in latest.slots)
                  LineupPitchSlotData(
                    line: slot.spec.line,
                    isCaptain: slot.spec.isCaptain,
                    owner: slot.owner,
                    label: slot.player.name,
                    isRevealed: true,
                    shirtNumber: slot.shirtNumber,
                  ),
              ],
            ),
            const SizedBox(height: MatchSpacing.small),
            LineupRoundRevealCard(
              round: latest,
              youId: youId,
              rivalName: rivalName,
              accuseRightPoints: scoring.accuseRight,
              onOpenSegmentResult: onOpenSegmentResult,
            ),
          ],
        ),
      ),
    );
  }
}
