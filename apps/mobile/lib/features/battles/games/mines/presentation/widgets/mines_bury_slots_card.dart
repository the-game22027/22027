import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Three-slot secret mines grid shown during the `MINES` burying phase.
class MinesBurySlotsCard extends StatelessWidget {
  const MinesBurySlotsCard({
    required this.buried,
    required this.total,
    super.key,
  });

  final List<MineRef> buried;

  /// `null` shows the mines buried so far and the next slot.
  final int? total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final slots = total ?? buried.length + 1;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.large,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: NightMatchColors.chalk.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.minesBuryYourMinesHeader(buried.length, slots),
                style: context.matchText.label.copyWith(fontSize: 13),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 14,
                    color: NightMatchColors.muted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    l10n.minesBuryHiddenTag,
                    style: context.matchText.caption,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < slots; i++) ...[
                if (i > 0) const SizedBox(width: MatchSpacing.small),
                Expanded(
                  child: _BurySlotTile(
                    index: i,
                    name: i < buried.length ? buried[i].player.name : null,
                    isNext: i == buried.length,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _BurySlotTile extends StatelessWidget {
  const _BurySlotTile({
    required this.index,
    required this.name,
    required this.isNext,
  });

  final int index;
  final String? name;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filled = name != null;
    final edge = filled || isNext
        ? NightMatchColors.accent
        : NightMatchColors.chalk.withValues(alpha: 0.16);

    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: filled
            ? NightMatchColors.accent.withValues(alpha: 0.10)
            : NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(color: edge, width: filled || isNext ? 1.5 : 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            l10n.minesBurySlotLabel(index + 1),
            style: context.matchText.digits.copyWith(
              fontSize: 12,
              fontFamilyFallback: [?context.matchText.label.fontFamily],
              color: filled || isNext
                  ? NightMatchColors.accent
                  : NightMatchColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name ??
                (isNext ? l10n.minesBurySlotNext : l10n.minesBurySlotWaiting),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.matchText.label.copyWith(
              fontSize: 12.5,
              height: 1.25,
              color: filled ? NightMatchColors.ink : NightMatchColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
