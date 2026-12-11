import 'package:flutter/widgets.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/actions/grid_actions.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_board_widget.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_cell_prompt.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_missed_alert_card.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_night_world.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_turn_views.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live turn view for `GRID` (`GridMyTurn.dc.html` & `GridRivalMissed.dc.html`).
class GridLiveRoundView extends StatelessWidget {
  const GridLiveRoundView({
    required this.battle,
    required this.round,
    required this.youId,
    required this.rivalName,
    required this.claimedNames,
    required this.activeCell,
    required this.actions,
    this.justClaimedCell,
    required this.onSelectCell,
    super.key,
  });

  final BattleState battle;
  final GridRound round;
  final String youId;
  final String rivalName;
  final Map<GridCell, String> claimedNames;
  final GridCell? activeCell;

  /// The cell the last `grid:claimed` took: it wears a ✓.
  final GridCell? justClaimedCell;
  final GridActions actions;
  final ValueChanged<GridCell> onSelectCell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMyTurn = round.turnParticipantId == youId;
    final cell = isMyTurn ? activeCell : null;
    final turnMs = battle.publicConfig['turnMs'];
    final visibleMiss =
        round.lastMiss != null &&
            (!isMyTurn || round.lastMiss!.participantId == youId)
        ? round.lastMiss
        : null;
    final prompt =
        cell != null &&
            cell.row < round.rows.length &&
            cell.col < round.cols.length
        ? describeGridCellPrompt(
            l10n,
            round.rows[cell.row],
            round.cols[cell.col],
          )
        : l10n.gridMyTurnHint;

    return BattleScaffold(
      // The light of the player on turn shines brighter (games UX pass §11.1).
      world: GridNightWorld(
        mode: isMyTurn ? GridNightMode.myTurn : GridNightMode.rivalTurn,
      ),
      bar: BattleBarOfState(battle: battle),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                MatchSpacing.screenGutter,
                MatchSpacing.medium,
                MatchSpacing.screenGutter,
                MatchSpacing.large,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // A new turn's pill slides in over the old one.
                  AnimatedSwitcher(
                    duration: findMotionDuration(
                      context,
                      const Duration(milliseconds: 260),
                    ),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, -0.4),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: GridTurnHeader(
                      key: ValueKey(isMyTurn),
                      isMyTurn: isMyTurn,
                      rivalName: rivalName,
                      deadline: round.turnDeadlineAt,
                    ),
                  ),
                  const SizedBox(height: MatchSpacing.large),
                  GridBoardWidget(
                    rows: round.rows,
                    cols: round.cols,
                    cellOwners: round.cellOwners,
                    claimedNames: claimedNames,
                    youId: youId,
                    rivalName: rivalName,
                    selectedCell: cell,
                    justClaimedCell: justClaimedCell,
                    lastMiss: visibleMiss,
                    onSelectCell: isMyTurn ? onSelectCell : null,
                  ),
                  const SizedBox(height: MatchSpacing.large),
                  if (visibleMiss != null)
                    GridMissedAlertCard(
                      miss: visibleMiss,
                      rows: round.rows,
                      cols: round.cols,
                      youId: youId,
                      rivalName: rivalName,
                    )
                  else
                    Text(
                      l10n.gridNoRepeatRule,
                      textAlign: TextAlign.center,
                      style: context.matchText.caption.copyWith(
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (!isMyTurn)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                MatchSpacing.screenGutter,
                0,
                MatchSpacing.screenGutter,
                34,
              ),
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: NightMatchColors.raised,
                  borderRadius: BorderRadius.circular(MatchRadius.medium),
                  border: Border.all(color: NightMatchColors.line),
                ),
                alignment: Alignment.center,
                child: Text(
                  l10n.gridTurnComingUp,
                  style: context.matchText.button,
                ),
              ),
            ),
        ],
      ),
      answerBar: isMyTurn && cell != null
          ? AnswerBar(
              prompt: prompt,
              placeholder: l10n.gridAnswerPlaceholder,
              sendLabel: l10n.gridAnswerSend,
              skipLabel: l10n.gridSkipTurn,
              onSkip: actions.skipTurn,
              deadline: round.turnDeadlineAt,
              totalTime: turnMs is num
                  ? Duration(milliseconds: turnMs.toInt())
                  : null,
              onSubmitted: (text) => actions.claimCell(cell, text),
            )
          : null,
    );
  }
}
