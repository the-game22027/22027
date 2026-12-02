import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Someone else's clue turn (`ImposterPlay`): who is writing, three dots, who is next and where
/// you are in the order.
class ImposterOthersTurnCard extends StatelessWidget {
  const ImposterOthersTurnCard({
    required this.speakerName,
    required this.waitLine,
    super.key,
  });

  final String speakerName;
  final String waitLine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.large,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: NightMatchColors.rival.withValues(alpha: 0.40),
        ),
      ),
      child: Column(
        children: [
          Text(
            l10n.imposterSpeakerTyping(speakerName),
            textAlign: TextAlign.center,
            style: context.matchText.label.copyWith(fontSize: 15),
          ),
          const SizedBox(height: MatchSpacing.small),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final alpha in const [1.0, 0.6, 0.3])
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 3,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: NightMatchColors.rival.withValues(alpha: alpha),
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(dimension: 8),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: MatchSpacing.small),
          Text(
            waitLine,
            style: context.matchText.caption.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// What happened to your clue (`ImposterMyClue`, `ImposterRefused`): the rule, a refusal in red,
/// or the clue you said in accent.
enum ImposterFeedTone { muted, wrong, mine }

class ImposterFeedLine extends StatelessWidget {
  const ImposterFeedLine({required this.text, required this.tone, super.key});

  final String text;
  final ImposterFeedTone tone;

  @override
  Widget build(BuildContext context) {
    final color = switch (tone) {
      ImposterFeedTone.wrong => NightMatchColors.wrong,
      ImposterFeedTone.mine => NightMatchColors.accent,
      ImposterFeedTone.muted => NightMatchColors.muted,
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.medium,
          vertical: MatchSpacing.small,
        ),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
          border: Border.all(
            color: tone == ImposterFeedTone.wrong
                ? NightMatchColors.wrong.withValues(alpha: 0.55)
                : NightMatchColors.line,
          ),
        ),
        child: Text(
          text,
          style: context.matchText.body.copyWith(
            fontSize: 12.5,
            height: 1.5,
            color: color,
          ),
        ),
      ),
    );
  }
}
