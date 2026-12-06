import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_card.dart';
import 'package:the_game/core/design/components/match_card_team_row.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Two-row team and score/stepper body of [MatchCard]. Each team shares a row with its own
/// score or stepper so RTL reading direction never flips which score belongs to whom.
class MatchCardScoreBody extends StatelessWidget {
  const MatchCardScoreBody({required this.card, super.key});

  final MatchCard card;

  @override
  Widget build(BuildContext context) {
    final dashColor = NightMatchColors.muted.withValues(alpha: 0.65);
    return switch (card.state) {
      MatchCardState.open || MatchCardState.predicted => _buildSteppers(
        card.state == MatchCardState.predicted
            ? NightMatchColors.accent
            : dashColor,
      ),
      MatchCardState.live || MatchCardState.finished => _buildScoreboard(),
      MatchCardState.locked ||
      MatchCardState.postponed ||
      MatchCardState.cancelled => Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MatchCardTeamRow(
                  code: card.homeCode,
                  name: card.homeName,
                  crestUrl: card.homeCrestUrl,
                ),
                const SizedBox(height: 6),
                MatchCardTeamRow(
                  code: card.awayCode,
                  name: card.awayName,
                  crestUrl: card.awayCrestUrl,
                ),
              ],
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Text(
            card.versusLabel,
            style: context.matchText.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: NightMatchColors.muted,
            ),
          ),
        ],
      ),
    };
  }

  Widget _buildSteppers(Color digitColor) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      MatchCardTeamRow(
        code: card.homeCode,
        name: card.homeName,
        crestUrl: card.homeCrestUrl,
        trailing: MatchCardScoreStepper(
          scoreText: card.homeScoreText,
          digitColor: digitColor,
          plusTooltip: card.plusHomeTooltip,
          minusTooltip: card.minusHomeTooltip,
          onPlus: card.onIncrementHome,
          onMinus: card.onDecrementHome,
        ),
      ),
      const SizedBox(height: 6),
      MatchCardTeamRow(
        code: card.awayCode,
        name: card.awayName,
        crestUrl: card.awayCrestUrl,
        trailing: MatchCardScoreStepper(
          scoreText: card.awayScoreText,
          digitColor: digitColor,
          plusTooltip: card.plusAwayTooltip,
          minusTooltip: card.minusAwayTooltip,
          onPlus: card.onIncrementAway,
          onMinus: card.onDecrementAway,
        ),
      ),
    ],
  );

  Widget _buildScoreboard() {
    final homeGoals = int.tryParse(card.homeScoreText);
    final awayGoals = int.tryParse(card.awayScoreText);
    final hasScores =
        card.state == MatchCardState.finished &&
        homeGoals != null &&
        awayGoals != null;
    final homeMuted = hasScores && homeGoals < awayGoals;
    final awayMuted = hasScores && awayGoals < homeGoals;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MatchCardTeamRow(
          code: card.homeCode,
          name: card.homeName,
          crestUrl: card.homeCrestUrl,
          isMuted: homeMuted,
          trailing: _ScoreDigit(text: card.homeScoreText, isMuted: homeMuted),
        ),
        const SizedBox(height: 6),
        MatchCardTeamRow(
          code: card.awayCode,
          name: card.awayName,
          crestUrl: card.awayCrestUrl,
          isMuted: awayMuted,
          trailing: _ScoreDigit(text: card.awayScoreText, isMuted: awayMuted),
        ),
      ],
    );
  }
}

class _ScoreDigit extends StatelessWidget {
  const _ScoreDigit({required this.text, required this.isMuted});

  final String text;
  final bool isMuted;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 28,
    child: Text(
      text,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      style: context.matchText.digits.copyWith(
        fontSize: 21,
        height: 1.05,
        color: isMuted ? NightMatchColors.muted : NightMatchColors.ink,
      ),
    ),
  );
}
