import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One clue on a row: being typed, not given yet, "مقالش حاجة", or its text.
class ImposterClueChip extends StatelessWidget {
  const ImposterClueChip({
    required this.isTyping,
    required this.isMe,
    this.clue,
    super.key,
  });

  final bool isTyping;
  final bool isMe;
  final ImposterClue? clue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final given = clue;
    final (text, background, edge, color) = isTyping
        ? (
            isMe ? l10n.imposterYourTurnChip : l10n.imposterTypingChip,
            NightMatchColors.accent.withValues(alpha: 0.10),
            NightMatchColors.accent.withValues(alpha: 0.6),
            NightMatchColors.accent,
          )
        : given == null
        ? (
            '',
            NightMatchColors.chalk.withValues(alpha: 0.03),
            NightMatchColors.faintLine,
            NightMatchColors.muted,
          )
        : given.text == null
        ? (
            l10n.imposterNoClue,
            NightMatchColors.chalk.withValues(alpha: 0.03),
            NightMatchColors.faintLine,
            NightMatchColors.muted,
          )
        : (
            given.text!,
            NightMatchColors.raisedHigh,
            NightMatchColors.faintLine,
            NightMatchColors.ink,
          );
    return Container(
      constraints: const BoxConstraints(minHeight: 34),
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.small,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: edge),
      ),
      child: Text(
        text,
        style: context.matchText.body.copyWith(
          fontSize: 12.5,
          height: 1.35,
          color: color,
        ),
      ),
    );
  }
}
