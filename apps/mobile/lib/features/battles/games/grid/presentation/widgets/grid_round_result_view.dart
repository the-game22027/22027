import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_board_widget.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_night_world.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_result_headline.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_reveal_reader.dart';

/// A Grid round's end (games UX pass §11.1): the board stays, its winning line drawn and its empty
/// cells showing sample answers, under a headline; the world lights the winner's side. No sheet.
class GridRoundResultView extends StatelessWidget {
  const GridRoundResultView({
    required this.battle,
    required this.revealed,
    required this.roundNo,
    required this.board,
    required this.claimedNames,
    required this.rivalName,
    required this.reportedQuestionIds,
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final GridRevealedRound revealed;
  final int roundNo;
  final GridRound? board;
  final Map<GridCell, String> claimedNames;
  final String rivalName;
  final Set<String> reportedQuestionIds;
  final ValueChanged<String>? onReportQuestion;

  @override
  Widget build(BuildContext context) {
    final board = this.board;
    return BattleScaffold(
      world: GridNightWorld(
        mode: revealed.didIWin
            ? GridNightMode.won
            : revealed.didRivalWin
            ? GridNightMode.lost
            : GridNightMode.drawn,
      ),
      bar: BattleBarOfState(battle: battle),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.large,
          MatchSpacing.screenGutter,
          MatchSpacing.large,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GridResultHeadline(
              momentKey: 'grid-result:${battle.battleId}:$roundNo',
              revealed: revealed,
              rows: board?.rows ?? const [],
              cols: board?.cols ?? const [],
              cellOwners: board?.cellOwners ?? const {},
              claimedNames: claimedNames,
              youId: battle.youParticipantId,
              rivalName: rivalName,
              hasReportedQuestion: reportedQuestionIds.contains(
                revealed.questionId,
              ),
              onReportQuestion: onReportQuestion == null
                  ? null
                  : () => onReportQuestion!(revealed.questionId),
            ),
            const SizedBox(height: MatchSpacing.extraLarge),
            if (board != null)
              GridBoardWidget(
                rows: board.rows,
                cols: board.cols,
                cellOwners: board.cellOwners,
                claimedNames: claimedNames,
                youId: battle.youParticipantId,
                rivalName: rivalName,
                winningLine: revealed.winningLine,
                sampleAnswers: revealed.sampleAnswers,
              ),
          ],
        ),
      ),
    );
  }
}
