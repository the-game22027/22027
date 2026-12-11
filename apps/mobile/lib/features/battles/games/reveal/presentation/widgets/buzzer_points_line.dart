import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/verdict_badge.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/buzzer_reveal.dart';

/// One player's line under the answer: their name, what they said with the server's verdict
/// (a ✓ in their colour, or a red ✕ with the answer struck through) and the crest of the club
/// they named, then their points for the round (`games-ux-pass.md` §2.3–2.5).
class BuzzerPointsLine extends StatelessWidget {
  const BuzzerPointsLine({
    required this.name,
    required this.points,
    required this.playerColor,
    required this.describeAnswer,
    this.answer,
    this.isRight = false,
    this.isAnimated = true,
    super.key,
  });

  final String name;
  final int points;

  /// Green for me, orange for the rival.
  final Color playerColor;

  /// «قلت: …» or «قال: …» around the answer, from the ARB files.
  final String Function(String answer) describeAnswer;
  final RevealedAnswer? answer;

  /// The server named this player a round winner; their answer was right.
  final bool isRight;
  final bool isAnimated;

  /// Stands in for the answer while the sentence is split around it.
  static const _answerMarker = '\u{E000}';

  @override
  Widget build(BuildContext context) {
    final answer = this.answer;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.matchText.label),
                if (answer != null) ...[
                  const SizedBox(height: MatchSpacing.tiny),
                  _buildAnswerNote(context, answer),
                ],
              ],
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Text(
            points > 0 ? '+$points' : '$points',
            textDirection: TextDirection.ltr,
            style: context.matchText.digits.copyWith(
              fontSize: 18,
              color: points > 0 || isRight
                  ? playerColor
                  : NightMatchColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerNote(BuildContext context, RevealedAnswer answer) {
    final style = context.matchText.caption.copyWith(
      color: NightMatchColors.muted,
    );
    final parts = describeAnswer(_answerMarker).split(_answerMarker);
    final logoUrl = answer.logoUrl;
    return Row(
      children: [
        VerdictBadge(
          isRight: isRight,
          color: playerColor,
          size: 18,
          isAnimated: isAnimated,
        ),
        const SizedBox(width: 6),
        if (logoUrl != null) ...[
          NetworkCrest(
            code: findInitialsOfName(answer.label),
            imageUrl: logoUrl,
            size: 20,
          ),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text.rich(
            TextSpan(
              style: style,
              children: [
                TextSpan(text: parts.first),
                TextSpan(
                  text: answer.label,
                  style: isRight
                      ? null
                      : TextStyle(
                          color: NightMatchColors.muted.withValues(alpha: 0.7),
                          decoration: TextDecoration.lineThrough,
                          decorationColor: NightMatchColors.muted,
                        ),
                ),
                if (parts.length > 1) TextSpan(text: parts.last),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
