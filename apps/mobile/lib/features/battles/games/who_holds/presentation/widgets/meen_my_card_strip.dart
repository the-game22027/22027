import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Compact strip above [AnswerBar] showing your hidden card, repick conditions, or repick show choice.
class MeenMyCardStrip extends StatelessWidget {
  const MeenMyCardStrip({
    this.myCard,
    this.pendingConditions,
    this.isChoosingRepick = false,
    this.onChooseCondition,
    this.onTapStrip,
    super.key,
  });

  final WhoHoldsMyCard? myCard;
  final WhoHoldsPendingConditions? pendingConditions;
  final bool isChoosingRepick;
  final ValueChanged<int>? onChooseCondition;
  final VoidCallback? onTapStrip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (isChoosingRepick && pendingConditions != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.medium),
          border: Border.all(
            color: NightMatchColors.yellowCard.withValues(alpha: 0.6),
            width: 1.5,
          ),
        ),
        child: Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.whoHoldsChooseHeading, style: context.matchText.caption),
            for (var i = 0; i < pendingConditions!.conditions.length; i++)
              ActionChip(
                label: Text(pendingConditions!.conditions[i].label),
                onPressed: onChooseCondition == null
                    ? null
                    : () => onChooseCondition!(i),
                backgroundColor: NightMatchColors.raisedHigh,
                labelStyle: context.matchText.caption.copyWith(
                  color: NightMatchColors.ink,
                ),
              ),
          ],
        ),
      );
    }

    final isRepick = pendingConditions != null && pendingConditions!.isRepick;
    if (!isRepick && myCard == null) return const SizedBox.shrink();

    final strip = Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isRepick
            ? NightMatchColors.card
            : NightMatchColors.yellowCard.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(
          color: NightMatchColors.yellowCard.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  isRepick
                      ? l10n.whoHoldsPlayNewConditionsLead
                      : l10n.whoHoldsCardStatusMine,
                  style: context.matchText.caption,
                ),
                if (!isRepick && myCard != null) ...[
                  Text(
                    myCard!.entityName,
                    style: context.matchText.headline.copyWith(
                      fontSize: 19,
                      height: 1.15,
                      color: NightMatchColors.yellowCard,
                    ),
                  ),
                  if (myCard!.shown != null)
                    _MiniChip(
                      text: l10n.whoHoldsCardShownPrefix(myCard!.shown!.label),
                    ),
                ] else if (pendingConditions != null)
                  for (final cond in pendingConditions!.conditions)
                    _MiniChip(text: cond.label),
              ],
            ),
          ),
          if (!isRepick && myCard != null)
            Text(
              l10n.whoHoldsPlayMyCardMeta(myCard!.openCount),
              style: context.matchText.caption.copyWith(fontSize: 11.5),
            ),
        ],
      ),
    );
    return onTapStrip == null
        ? strip
        : GestureDetector(onTap: onTapStrip, child: strip);
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
    decoration: BoxDecoration(
      color: NightMatchColors.raisedHigh,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
    ),
    child: Text(
      text,
      style: context.matchText.caption.copyWith(
        fontSize: 11.5,
        color: NightMatchColors.ink,
      ),
    ),
  );
}
