import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_state.dart';
import 'package:the_game/features/home/presentation/widgets/hub_match_card_tile.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One stop on the day's time rail (`MainNextB`): a node on the rail, the kickoff time, and the
/// match cards that start then. The rail is red down to the last live match.
class MatchesTimeSlotTile extends StatelessWidget {
  const MatchesTimeSlotTile({
    required this.slot,
    required this.isRailLit,
    required this.ownPredictions,
    required this.nowUtc,
    required this.onAdjustPrediction,
    required this.onOpenMatch,
    super.key,
  });

  final MatchesTimeSlot slot;

  /// True for the slots up to the last live one: their part of the rail is red.
  final bool isRailLit;
  final Map<String, HubOwnPrediction> ownPredictions;
  final DateTime nowUtc;
  final void Function(
    HubMatch match, {
    required bool isHome,
    required int delta,
  })
  onAdjustPrediction;
  final ValueChanged<HubMatch> onOpenMatch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.matchText;
    final isLive = slot.hasLiveMatch;
    final timeParts = formatMatchKickoffTime(slot.kickoffAt, l10n).split(' ');
    final competitions = {
      for (final match in slot.matches) match.competitionName,
    };
    final sharedCompetition = competitions.length == 1
        ? competitions.first
        : null;
    final timeColor = isLive ? NightMatchColors.wrong : NightMatchColors.ink;
    return Stack(
      children: [
        PositionedDirectional(
          start: 6,
          top: 10,
          bottom: 0,
          width: 2,
          child: ColoredBox(
            color: isRailLit
                ? NightMatchColors.wrong.withValues(alpha: 0.55)
                : NightMatchColors.faintLine,
          ),
        ),
        PositionedDirectional(
          start: 0,
          top: 4,
          width: 14,
          height: 14,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isLive ? NightMatchColors.wrong : NightMatchColors.amber,
              shape: BoxShape.circle,
              border: Border.all(color: NightMatchColors.pitchNight, width: 3),
              boxShadow: isLive
                  ? [
                      const BoxShadow(
                        color: NightMatchColors.wrong,
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 28, bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      timeParts.first,
                      style: text.digits.copyWith(
                        fontSize: 18,
                        color: timeColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.small),
                  Text(
                    [
                      if (timeParts.length > 1) timeParts.last,
                      if (isLive) l10n.matchesSlotLive,
                    ].join(' · '),
                    style: text.caption.copyWith(
                      fontSize: 12,
                      color: timeColor,
                    ),
                  ),
                  const Spacer(),
                  if (sharedCompetition != null)
                    Flexible(
                      child: Text(
                        sharedCompetition,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.caption.copyWith(fontSize: 12),
                      ),
                    ),
                ],
              ),
              for (final match in slot.matches) ...[
                if (sharedCompetition == null) ...[
                  const SizedBox(height: MatchSpacing.small),
                  Text(
                    match.competitionName,
                    style: text.caption.copyWith(fontSize: 12),
                  ),
                ],
                const SizedBox(height: MatchSpacing.small),
                HubMatchCardTile(
                  match: match,
                  ownPrediction: ownPredictions[match.id],
                  nowUtc: nowUtc,
                  onAdjustPrediction: ({required isHome, required delta}) =>
                      onAdjustPrediction(match, isHome: isHome, delta: delta),
                  onTap: () => onOpenMatch(match),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
