import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_reveal.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_round.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_board.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_board_geometry.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_cell_style.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_field_world.dart';
import 'package:the_game/features/battles/games/hex/presentation/widgets/hex_result_texts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// After a board (`HexResult`): who connected, the board with the winning path, and a summary.
/// [lastBoard] is the round as last seen, for its letters, sides, picks and clears.
class HexResultView extends StatelessWidget {
  const HexResultView({
    required this.battle,
    required this.reveal,
    required this.lastBoard,
    required this.isSegmentOver,
    this.onReportQuestion,
    super.key,
  });

  final BattleState battle;
  final HexReveal reveal;
  final HexRound lastBoard;
  final bool isSegmentOver;
  final ValueChanged<String>? onReportQuestion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final youId = battle.youParticipantId;
    final rival = findRivalPlayer(battle);
    final rivalName = rival?.displayName ?? '';
    final texts = HexResultTexts(
      reveal: reveal,
      board: lastBoard,
      youId: youId,
      rivalId: rival?.participantId ?? '',
      rivalName: rivalName,
      config: battle.publicConfig,
      l10n: l10n,
    );
    final isWestEast = lastBoard.sides[youId] != HexSide.northSouth;
    final isWon = reveal.winnerIds.contains(youId);
    final isNoWinner = reveal.winnerIds.isEmpty;
    final winnerIsWestEast = isWon == isWestEast;
    final segment = battle.segments
        .where((each) => each.segmentNo == battle.currentSegmentNo)
        .firstOrNull;
    HexCellOwner ownerOf(int cell) => switch (reveal.owners[cell]) {
      null => HexCellOwner.none,
      final owner when owner == youId => HexCellOwner.mine,
      _ => HexCellOwner.rival,
    };
    return BattleScaffold(
      world: HexFieldWorld(
        mode: isNoWinner
            ? HexFieldMode.calm
            : isWon
            ? HexFieldMode.win
            : HexFieldMode.loss,
        presence: WorldPresence.faint,
      ),
      bar: BattleBarOfState(
        battle: battle,
        roundLabel: segment == null
            ? null
            : l10n.hexRoundLabel(reveal.roundNo, segment.roundCount),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.small,
          MatchSpacing.screenGutter,
          MatchSpacing.extraLarge + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              texts.headline,
              textAlign: TextAlign.center,
              style: context.matchText.headline.copyWith(
                fontSize: 38,
                height: 1.08,
                color: isNoWinner
                    ? NightMatchColors.ink
                    : isWon
                    ? NightMatchColors.right
                    : NightMatchColors.wrong,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            texts.summary,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: MatchSpacing.medium),
          HexBoard(
            geometry: HexBoardGeometry.result,
            letters: lastBoard.board,
            styles: [
              for (var cell = 0; cell < lastBoard.board.length; cell++)
                HexCellStyle.forResult(
                  owner: cell < reveal.owners.length
                      ? ownerOf(cell)
                      : HexCellOwner.none,
                  isOnPath: reveal.path.contains(cell),
                ),
            ],
            westEastColor: isWestEast
                ? NightMatchColors.accent
                : NightMatchColors.rival,
            northSouthColor: isWestEast
                ? NightMatchColors.rival
                : NightMatchColors.accent,
            westEastOpacity: isNoWinner ? 0.55 : (winnerIsWestEast ? 1 : 0.28),
            northSouthOpacity: isNoWinner
                ? 0.55
                : (winnerIsWestEast ? 0.28 : 1),
            borderColor: isNoWinner
                ? NightMatchColors.chalk.withValues(alpha: 0.22)
                : (isWon ? NightMatchColors.right : NightMatchColors.rival)
                      .withValues(alpha: 0.45),
            path: reveal.path,
          ),
          const SizedBox(height: 10),
          texts.buildSummary(),
          const SizedBox(height: MatchSpacing.large),
          if (!isSegmentOver)
            Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: NightMatchColors.raised,
                borderRadius: BorderRadius.circular(MatchRadius.medium),
                border: Border.all(color: NightMatchColors.line),
              ),
              child: Text(
                l10n.hexNextBoardSoon,
                style: context.matchText.button,
              ),
            ),
          if (onReportQuestion != null)
            TextButton(
              onPressed: () => onReportQuestion!(reveal.questionId),
              style: TextButton.styleFrom(
                foregroundColor: NightMatchColors.muted,
                minimumSize: const Size.fromHeight(MatchSizes.touchTarget),
              ),
              child: Text(l10n.hexReportLink),
            ),
        ],
      ),
    );
  }
}
