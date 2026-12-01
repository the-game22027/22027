import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_results.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_reveal.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_result_rooms.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_reveal_texts.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_segment_score.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The end of a الخيط segment (`ThreadResult`): who won it, one tab per thread, and the chosen
/// thread room by room with how far each player got.
class ThreadSegmentResultView extends StatefulWidget {
  const ThreadSegmentResultView({
    required this.battle,
    required this.reveals,
    required this.results,
    this.jumpedFromRoomByRound = const {},
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final List<ThreadReveal> reveals;
  final List<SegmentResult> results;
  final Map<int, int> jumpedFromRoomByRound;
  final ValueChanged<String>? onReportQuestion;

  @override
  State<ThreadSegmentResultView> createState() =>
      _ThreadSegmentResultViewState();
}

class _ThreadSegmentResultViewState extends State<ThreadSegmentResultView> {
  late int _shown = widget.reveals.length - 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final battle = widget.battle;
    final youId = battle.youParticipantId;
    final rival = findRivalPlayer(battle);
    final rivalId = rival?.participantId ?? '';
    final rivalName = rival?.displayName ?? '';
    final mine = widget.results
        .where((r) => r.participantId == youId)
        .firstOrNull;
    final theirs = widget.results
        .where((r) => r.participantId == rivalId)
        .firstOrNull;
    final isDraw = mine != null && theirs != null && mine.place == theirs.place;
    final youWon = !isDraw && mine?.place == 1;
    final reveal = widget.reveals[_shown.clamp(0, widget.reveals.length - 1)];
    final threadWon = reveal.winnerIds.contains(youId);
    return BattleScaffold(
      world: ThreadWorld(
        mode: threadWon
            ? ThreadMode.win
            : reveal.winnerIds.isEmpty
            ? ThreadMode.calm
            : ThreadMode.lose,
        myRoom: reveal.findRoomReachedBy(youId),
        rivalRoom: reveal.findRoomReachedBy(rivalId),
        // Faint, so the doors near the top never cut through the text on top of them.
        presence: WorldPresence.faint,
      ),
      bar: BattleBarOfState(battle: battle),
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.small,
          MatchSpacing.screenGutter,
          MatchSpacing.extraLarge + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Text(
            isDraw
                ? l10n.threadSegmentDrawn
                : youWon
                ? l10n.threadSegmentWon
                : l10n.threadSegmentLost,
            textAlign: TextAlign.center,
            style: context.matchText.headline.copyWith(
              fontSize: 36,
              height: 1.1,
              color: youWon
                  ? NightMatchColors.right
                  : isDraw
                  ? NightMatchColors.ink
                  : NightMatchColors.wrong,
            ),
          ),
          if (mine != null && theirs != null)
            ThreadSegmentScore(
              myPoints: mine.points,
              rivalPoints: theirs.points,
            ),
          const SizedBox(height: MatchSpacing.large),
          ThreadResultTabs(
            reveals: widget.reveals,
            shown: _shown,
            youId: youId,
            rivalName: rivalName,
            onPick: (index) => setState(() => _shown = index),
          ),
          const SizedBox(height: MatchSpacing.medium),
          ThreadResultRooms(
            reveal: reveal,
            summary: describeThreadEnding(
              reveal,
              youId: youId,
              rivalId: rivalId,
              rivalName: rivalName,
              l10n: l10n,
            ),
            youId: youId,
            rivalId: rivalId,
            rivalName: rivalName,
            jumpedFromRoom: widget.jumpedFromRoomByRound[reveal.roundNo],
          ),
          if (widget.onReportQuestion != null)
            TextButton(
              onPressed: () => widget.onReportQuestion!(reveal.questionId),
              style: TextButton.styleFrom(
                foregroundColor: NightMatchColors.muted,
                minimumSize: const Size.fromHeight(MatchSizes.touchTarget),
              ),
              child: Text(l10n.threadReportLink),
            ),
        ],
      ),
    );
  }
}
