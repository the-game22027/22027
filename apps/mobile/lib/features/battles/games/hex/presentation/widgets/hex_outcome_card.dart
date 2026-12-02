import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/hex/domain/models/hex_race_outcome.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// How the last race ended (`HexClaimed`), shown above the next pick: the server goes straight
/// on to the next turn, so this card stays while it runs.
class HexOutcomeCard extends StatelessWidget {
  const HexOutcomeCard({
    required this.outcome,
    required this.letter,
    required this.otherNames,
    required this.youId,
    required this.rivalName,
    required this.answerSeconds,
    super.key,
  });

  final HexRaceOutcome outcome;
  final String letter;
  final List<EntityRef> otherNames;
  final String youId;
  final String rivalName;
  final int answerSeconds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final answer = outcome.player?.name ?? '';
    final isMine = outcome.winnerId == youId;
    final (headline, line, color) = switch (outcome.winnerId) {
      null => (
        l10n.hexOutcomeExpired,
        l10n.hexOutcomeExpiredLine(answerSeconds),
        NightMatchColors.ink,
      ),
      _ when isMine => (
        l10n.hexOutcomeYouTook(answer),
        l10n.hexOutcomeYouTookLine(rivalName, outcome.question),
        NightMatchColors.right,
      ),
      _ => (
        l10n.hexOutcomeRivalTook(rivalName, answer),
        l10n.hexOutcomeRivalTookLine(rivalName, letter, outcome.question),
        NightMatchColors.rival,
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.all(14),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.large),
          border: Border.all(
            color: outcome.winnerId == null
                ? NightMatchColors.chalk.withValues(alpha: 0.18)
                : color.withValues(alpha: 0.45),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    headline,
                    style: context.matchText.headline.copyWith(
                      fontSize: 22,
                      height: 1.1,
                      color: color,
                    ),
                  ),
                ),
                Pill(label: l10n.hexLetterPill(letter), compact: true),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              line,
              style: context.matchText.body.copyWith(fontSize: 13, height: 1.5),
            ),
            if (otherNames.isNotEmpty) ...[
              const SizedBox(height: MatchSpacing.small),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MatchSpacing.medium,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: NightMatchColors.raised,
                  borderRadius: BorderRadius.circular(MatchRadius.small + 2),
                  border: Border.all(color: NightMatchColors.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.hexOtherNamesTitle(letter),
                      style: context.matchText.label.copyWith(
                        fontSize: 11.5,
                        color: NightMatchColors.muted,
                      ),
                    ),
                    const SizedBox(height: MatchSpacing.tiny),
                    Text(
                      otherNames.take(4).map((name) => name.name).join('، '),
                      style: context.matchText.body.copyWith(
                        fontSize: 12.5,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
