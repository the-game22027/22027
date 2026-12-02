import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_match_header.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_slot_node.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_reveal_reader.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One starter row inside `LineupSegmentResultView` (`LineupResult.dc.html`).
class LineupStarterRow extends StatelessWidget {
  const LineupStarterRow({
    required this.slot,
    required this.rivalName,
    super.key,
  });

  final LineupRevealedSlot slot;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (byLabel, byBg, byFg) = switch (slot.owner) {
      LineupSlotOwner.me => (
        l10n.battleYou,
        NightMatchColors.accent,
        NightMatchColors.onAccent,
      ),
      LineupSlotOwner.rival => (
        rivalName,
        NightMatchColors.rival,
        NightMatchColors.pitchNight,
      ),
      LineupSlotOwner.shown => (
        l10n.lineupOwnerShown,
        NightMatchColors.disabled,
        NightMatchColors.ink,
      ),
      LineupSlotOwner.none => (
        l10n.lineupOwnerNobody,
        NightMatchColors.wrong.withValues(alpha: 0.16),
        NightMatchColors.wrong,
      ),
    };
    return Container(
      height: 30,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchSpacing.small),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '${slot.shirtNumber ?? '-'}',
              textAlign: TextAlign.center,
              style: context.matchText.digits.copyWith(
                fontSize: 14,
                color: NightMatchColors.muted,
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Expanded(
            child: Text(
              slot.player.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.label.copyWith(fontSize: 12.5),
            ),
          ),
          if (slot.spec.isCaptain) ...[
            Container(
              width: 18,
              height: 16,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: NightMatchColors.accent,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                'C',
                style: context.matchText.digits.copyWith(
                  fontSize: 10,
                  color: NightMatchColors.onAccent,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          SizedBox(
            width: 58,
            child: Text(
              translateLineupRole(slot.spec, l10n),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.caption.copyWith(fontSize: 10.5),
            ),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 52),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 6,
              vertical: 1,
            ),
            decoration: BoxDecoration(
              color: byBg,
              borderRadius: BorderRadius.circular(MatchRadius.pill),
            ),
            child: Text(
              byLabel,
              textAlign: TextAlign.center,
              style: context.matchText.caption.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: byFg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
