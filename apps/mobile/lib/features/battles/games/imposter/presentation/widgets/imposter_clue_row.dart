import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_clue_chip.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One player's row on the clue board: initials, name, the imposter tag, the clues, the votes.
class ImposterClueRow extends StatelessWidget {
  const ImposterClueRow({
    required this.participantId,
    required this.isMe,
    required this.name,
    required this.clueRounds,
    required this.clues,
    required this.turn,
    required this.isImposter,
    required this.votes,
    this.avatarUrl,
    super.key,
  });

  final String participantId;
  final bool isMe;
  final String name;
  final String? avatarUrl;
  final int clueRounds;
  final List<ImposterClue> clues;
  final ImposterTurnView? turn;
  final bool isImposter;
  final int? votes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = isMe ? NightMatchColors.accent : NightMatchColors.rival;
    final isSpeaking = turn?.participantId == participantId;
    return Container(
      constraints: const BoxConstraints(minHeight: 50),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.small,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
        border: Border.all(
          color: isImposter
              ? NightMatchColors.wrong
              : isSpeaking
              ? NightMatchColors.accent
              : NightMatchColors.raised,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: NightMatchColors.raisedHigh,
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 1.5),
            ),
            child: AvatarPhoto(
              url: avatarUrl,
              size: 27,
              fallback: Text(
                findInitialsOfName(name).replaceAll(' ', ''),
                style: context.matchText.label.copyWith(
                  fontSize: 10.5,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          SizedBox(
            width: 48,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.matchText.label.copyWith(fontSize: 12),
                ),
                if (isImposter)
                  Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 5,
                    ),
                    decoration: BoxDecoration(
                      color: NightMatchColors.wrong,
                      borderRadius: BorderRadius.circular(MatchRadius.pill),
                    ),
                    child: Text(
                      l10n.imposterTag,
                      style: context.matchText.label.copyWith(
                        fontSize: 9.5,
                        color: NightMatchColors.pitchNight,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          for (var clueRound = 1; clueRound <= clueRounds; clueRound++) ...[
            const SizedBox(width: MatchSpacing.small),
            Expanded(
              child: ImposterClueChip(
                isTyping: isSpeaking && turn?.clueRound == clueRound,
                isMe: isMe,
                clue: clues
                    .where(
                      (clue) =>
                          clue.participantId == participantId &&
                          clue.clueRound == clueRound,
                    )
                    .firstOrNull,
              ),
            ),
          ],
          if (votes != null)
            SizedBox(
              width: 34,
              child: Text(
                '$votes',
                textAlign: TextAlign.center,
                style: context.matchText.digits.copyWith(
                  fontSize: 14,
                  color: votes! > 0
                      ? NightMatchColors.wrong
                      : NightMatchColors.disabled,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
