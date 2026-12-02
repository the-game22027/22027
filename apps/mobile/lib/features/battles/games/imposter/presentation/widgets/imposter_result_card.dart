import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/imposter/domain/models/imposter_reveal.dart';
import 'package:the_game/features/battles/games/imposter/presentation/widgets/imposter_vote_rows.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The round's story in `ImposterResult`: the headline, the secret and the imposter, the votes,
/// the last guess (never what was typed) and the imposter's clues.
class ImposterResultCard extends StatelessWidget {
  const ImposterResultCard({
    required this.reveal,
    required this.youId,
    required this.nameOf,
    required this.guessPoints,
    super.key,
  });

  final ImposterReveal reveal;
  final String youId;
  final String Function(String participantId) nameOf;
  final int guessPoints;

  /// The clue order, from the clues as given.
  List<String> get _voters {
    final order = <String>[];
    for (final clue in reveal.clues) {
      if (!order.contains(clue.participantId)) order.add(clue.participantId);
    }
    for (final voter in reveal.votes.keys) {
      if (!order.contains(voter)) order.add(voter);
    }
    return order;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMine = reveal.imposterId == youId;
    final isRight = reveal.isGuessRight ?? false;
    final headline = isMine
        ? (!reveal.isCaught
              ? l10n.imposterHeadYouEscaped
              : isRight
              ? l10n.imposterHeadYouCaughtRight
              : l10n.imposterHeadYouCaught)
        : (!reveal.isCaught
              ? l10n.imposterHeadEscaped
              : isRight
              ? l10n.imposterHeadCaughtRight
              : l10n.imposterHeadCaught);
    final isGood = (reveal.pointsByParticipant[youId] ?? 0) > 0;
    final caption = context.matchText.caption.copyWith(fontSize: 13);
    final strong = context.matchText.label.copyWith(fontSize: 13);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            headline,
            textAlign: TextAlign.center,
            style: context.matchText.headline.copyWith(
              fontSize: 32,
              height: 1.15,
              color: isGood ? NightMatchColors.right : NightMatchColors.wrong,
            ),
          ),
        ),
        Text.rich(
          TextSpan(
            style: caption,
            children: [
              TextSpan(text: '${l10n.imposterResultPlayer} '),
              TextSpan(text: reveal.secret.name, style: strong),
              TextSpan(text: ' · ${l10n.imposterResultImposter} '),
              TextSpan(
                text: nameOf(reveal.imposterId),
                style: strong.copyWith(color: NightMatchColors.wrong),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: MatchSpacing.medium),
        Container(
          padding: const EdgeInsetsDirectional.all(MatchSpacing.medium),
          decoration: BoxDecoration(
            color: NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.large),
            border: Border.all(color: NightMatchColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.imposterVotesTitle,
                style: context.matchText.label.copyWith(
                  fontSize: 12,
                  color: NightMatchColors.muted,
                ),
              ),
              const SizedBox(height: 6),
              ImposterVoteRows(
                reveal: reveal,
                voters: _voters,
                youId: youId,
                nameOf: nameOf,
              ),
              const SizedBox(height: MatchSpacing.tiny),
              Text(
                !reveal.isCaught
                    ? l10n.imposterGuessLineNone
                    : isRight
                    ? l10n.imposterGuessLineRight(
                        reveal.secret.name,
                        guessPoints,
                      )
                    : l10n.imposterGuessLineWrong,
                style: context.matchText.body.copyWith(
                  fontSize: 11.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: MatchSpacing.small),
              Text(
                l10n.imposterImposterClues,
                style: context.matchText.label.copyWith(
                  fontSize: 12,
                  color: NightMatchColors.muted,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final clue in reveal.clues.where(
                    (clue) => clue.participantId == reveal.imposterId,
                  )) ...[
                    Expanded(
                      child: Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: MatchSpacing.small,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: NightMatchColors.raisedHigh,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: NightMatchColors.wrong.withValues(
                              alpha: 0.35,
                            ),
                          ),
                        ),
                        child: Text(
                          clue.text ?? l10n.imposterNoClue,
                          style: context.matchText.body.copyWith(
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
