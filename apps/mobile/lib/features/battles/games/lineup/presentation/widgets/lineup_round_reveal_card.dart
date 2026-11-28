import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_slot_node.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_reveal_reader.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Bottom summary card on `LineupReveal.dc.html` (`section aria-label="نتيجة الجولة"`).
class LineupRoundRevealCard extends StatelessWidget {
  const LineupRoundRevealCard({
    required this.round,
    required this.youId,
    required this.rivalName,
    required this.accuseRightPoints,
    required this.onOpenSegmentResult,
    super.key,
  });

  final LineupRevealedRound round;
  final String youId;
  final String rivalName;
  final int accuseRightPoints;
  final VoidCallback onOpenSegmentResult;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (
      headline,
      headlineColor,
      edgeColor,
    ) = round.mePoints > round.rivalPoints
        ? (
            l10n.lineupRoundForMe,
            NightMatchColors.right,
            NightMatchColors.right.withValues(alpha: 0.45),
          )
        : round.mePoints < round.rivalPoints
        ? (
            l10n.lineupRoundForRival(rivalName),
            NightMatchColors.wrong,
            NightMatchColors.wrong.withValues(alpha: 0.45),
          )
        : (l10n.lineupRoundDraw, NightMatchColors.ink, NightMatchColors.line);
    final unmaskedText = switch (round.fakeUnmaskedBy) {
      final id? when id == youId => l10n.lineupUnmaskedByMe(accuseRightPoints),
      final _? => l10n.lineupUnmaskedByRival(rivalName, accuseRightPoints),
      null => l10n.lineupUnmaskedByNobody,
    };
    final missed = [
      for (final slot in round.slots)
        if (slot.owner == LineupSlotOwner.none) slot.player.name,
    ];
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: edgeColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  headline,
                  style: context.matchText.headline.copyWith(
                    fontSize: 30,
                    height: 1.1,
                    color: headlineColor,
                  ),
                ),
              ),
              Text(
                round.isComplete
                    ? l10n.lineupCompleteReason
                    : l10n.lineupTimeUpReason,
                style: context.matchText.caption,
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.small),
          Row(
            children: [
              Expanded(
                child: _ScoreTile(
                  name: l10n.battleYou,
                  points: round.mePoints,
                  color: NightMatchColors.amber,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ScoreTile(
                  name: rivalName,
                  points: round.rivalPoints,
                  color: NightMatchColors.rival,
                ),
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.small),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 10,
              vertical: MatchSpacing.small,
            ),
            decoration: BoxDecoration(
              color: NightMatchColors.raised,
              borderRadius: BorderRadius.circular(MatchRadius.small),
              border: Border.all(
                color: NightMatchColors.wrong.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.lineupFakeHeading(round.fakeName),
                  style: context.matchText.label.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  '${l10n.lineupBenchReason} · $unmaskedText',
                  style: context.matchText.caption.copyWith(fontSize: 11.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: MatchSpacing.small),
          Text(
            missed.isEmpty
                ? l10n.lineupAllFound
                : l10n.lineupMissedNames(missed.join('، ')),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.matchText.caption.copyWith(fontSize: 11.5),
          ),
          const SizedBox(height: MatchSpacing.medium),
          SecondaryButton(
            key: const Key('lineup-open-result'),
            label: l10n.lineupResultButton,
            onPressed: onOpenSegmentResult,
          ),
        ],
      ),
    );
  }
}

class _ScoreTile extends StatelessWidget {
  const _ScoreTile({
    required this.name,
    required this.points,
    required this.color,
  });

  final String name;
  final int points;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.small),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.matchText.caption.copyWith(
              fontSize: 12.5,
              color: NightMatchColors.ink,
            ),
          ),
        ),
        Text(
          '$points',
          style: context.matchText.digits.copyWith(fontSize: 15, color: color),
        ),
      ],
    ),
  );
}
