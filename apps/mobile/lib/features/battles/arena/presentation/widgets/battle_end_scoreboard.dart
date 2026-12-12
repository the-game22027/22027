import 'package:flutter/material.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_end_side.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/count_up_number.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The final whistle's scoreboard: you and your rival face to face with your photos, the score in
/// place points between you (the winner's number lit, the loser's dimmed), and what the match
/// adds to the ranking under it.
class BattleEndScoreboard extends StatelessWidget {
  const BattleEndScoreboard({
    required this.battle,
    required this.pointsLine,
    required this.hasPoints,
    super.key,
  });

  final BattleState battle;
  final String pointsLine;
  final bool hasPoints;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = findMyPlayer(battle);
    final rival = findRivalPlayer(battle);
    final mine = battle.placePointsOf(battle.youParticipantId);
    final theirs = rival == null
        ? 0
        : battle.placePointsOf(rival.participantId);
    final digits = context.matchText.digits.copyWith(fontSize: 58, height: 1);
    Color scoreColor(int score, int other, Color win) => score > other
        ? win
        : score < other
        ? NightMatchColors.muted
        : NightMatchColors.ink;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.large,
        MatchSpacing.extraLarge,
        MatchSpacing.large,
        MatchSpacing.large,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(MatchRadius.card),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Opaque, so the pitch lines behind the screen never cross the score.
          colors: [NightMatchColors.raisedHigh, NightMatchColors.card],
        ),
        border: Border.all(
          color: NightMatchColors.chalk.withValues(alpha: .16),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: BattleEndSide(
                  player: me,
                  label: l10n.battleYou,
                  isMe: true,
                  isWinner: mine > theirs,
                ),
              ),
              CountUpNumber(
                value: mine,
                duration: const Duration(milliseconds: 900),
                style: digits.copyWith(
                  color: scoreColor(mine, theirs, NightMatchColors.accent),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MatchSpacing.medium,
                ),
                child: Text(
                  '-',
                  style: digits.copyWith(
                    fontSize: 34,
                    color: NightMatchColors.disabled,
                  ),
                ),
              ),
              CountUpNumber(
                value: theirs,
                duration: const Duration(milliseconds: 900),
                style: digits.copyWith(
                  color: scoreColor(theirs, mine, NightMatchColors.rival),
                ),
              ),
              Expanded(
                child: BattleEndSide(
                  player: rival,
                  label: rival?.displayName ?? '',
                  isMe: false,
                  isWinner: theirs > mine,
                ),
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.large),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(MatchRadius.pill),
              color: hasPoints
                  ? NightMatchColors.yellowCard.withValues(alpha: .14)
                  : NightMatchColors.chalk.withValues(alpha: .06),
              border: Border.all(
                color: hasPoints
                    ? NightMatchColors.yellowCard.withValues(alpha: .5)
                    : NightMatchColors.faintLine,
              ),
            ),
            child: Text(
              pointsLine,
              textAlign: TextAlign.center,
              style: context.matchText.label.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: hasPoints
                    ? NightMatchColors.yellowCard
                    : NightMatchColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
