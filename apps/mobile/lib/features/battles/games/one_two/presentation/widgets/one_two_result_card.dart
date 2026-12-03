import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_reveal.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_result_rows.dart';
import 'package:the_game/features/battles/games/one_two/presentation/widgets/one_two_texts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "الرالي بالدليل" in `OneTwoResult`: the dropped answer and why, the rally from its seed with
/// each match as evidence, and the right names nobody said.
class OneTwoResultCard extends StatelessWidget {
  const OneTwoResultCard({
    required this.reveal,
    required this.youId,
    required this.rivalName,
    this.missedEntity,
    super.key,
  });

  final OneTwoReveal reveal;
  final String youId;
  final String rivalName;

  /// What the missed text matched, from `oneTwo:missed`; the reveal does not repeat it.
  final EntityRef? missedEntity;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final miss = reveal.miss;
    final isMissed = reveal.endReason == OneTwoEndReason.missed;
    final caption = context.matchText.caption.copyWith(fontSize: 12);
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (miss != null) ...[
            OneTwoMissedBox(
              who: miss.participantId == youId
                  ? l10n.oneTwoYouSaid
                  : l10n.oneTwoRivalSaid(rivalName),
              name: missedEntity?.name,
              why: describeMissReason(miss.reason, l10n),
            ),
            const SizedBox(height: MatchSpacing.small),
          ],
          Text(
            l10n.oneTwoChainFromStart,
            style: context.matchText.label.copyWith(fontSize: 12),
          ),
          const SizedBox(height: MatchSpacing.small),
          OneTwoChainItem(
            number: 1,
            name: reveal.seed.name,
            by: l10n.oneTwoSeedTag,
            color: NightMatchColors.muted,
            evidence: l10n.oneTwoSeedEvidence,
          ),
          for (final (index, link) in reveal.chain.indexed)
            OneTwoChainItem(
              number: index + 2,
              name: link.entity.name,
              by: link.returnedBy == youId ? l10n.oneTwoYou : rivalName,
              color: link.returnedBy == youId
                  ? NightMatchColors.accent
                  : NightMatchColors.rival,
              evidence:
                  '${describePassChip(link.passType, l10n)} · ${link.evidence}',
            ),
          const SizedBox(height: MatchSpacing.small),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 10,
              vertical: MatchSpacing.small,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
              border: Border.all(color: NightMatchColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMissed
                      ? l10n.oneTwoExamplesTitle
                      : l10n.oneTwoNextRallyTitle,
                  style: context.matchText.label.copyWith(fontSize: 12),
                ),
                const SizedBox(height: MatchSpacing.tiny),
                Text(
                  !isMissed
                      ? l10n.oneTwoNextRallyLine
                      : reveal.examples.isEmpty
                      ? l10n.oneTwoExamplesNone
                      : reveal.examples.map((name) => name.name).join('، '),
                  style: caption.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
