import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_pot_bar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Stack of constraint cards on the table (`PressPlay.dc.html` `section aria-label="الكروت على الترابيزة"`).
class HighPressStackSection extends StatelessWidget {
  const HighPressStackSection({
    required this.stack,
    required this.pots,
    required this.maxDepth,
    required this.youId,
    required this.rivalName,
    super.key,
  });

  final List<StackedPressCard> stack;
  final List<int> pots;
  final int maxDepth;
  final String youId;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final depth = stack.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                l10n.highPressStackHeading,
                style: context.matchText.caption,
              ),
            ),
            Text(
              l10n.highPressCardCount(depth, maxDepth),
              style: context.matchText.caption.copyWith(
                color: NightMatchColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (var i = 0; i < maxDepth; i++) ...[
          if (i > 0) const SizedBox(height: 6),
          if (i < stack.length)
            _StackedRow(
              entry: stack[i],
              isTop: i == depth - 1,
              youId: youId,
              rivalName: rivalName,
            )
          else
            _EmptyStackRow(
              slotNumber: i + 1,
              pot: i < pots.length ? pots[i] : (pots.lastOrNull ?? 0),
            ),
        ],
      ],
    );
  }
}

class _StackedRow extends StatelessWidget {
  const _StackedRow({
    required this.entry,
    required this.isTop,
    required this.youId,
    required this.rivalName,
  });

  final StackedPressCard entry;
  final bool isTop;
  final String youId;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (byText, byColor) = switch (entry.addedBy) {
      null => (l10n.highPressBaseBadge, NightMatchColors.muted),
      final id when id == youId => (l10n.battleYou, NightMatchColors.accent),
      _ => (rivalName, NightMatchColors.rival),
    };
    return Container(
      height: 44,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isTop ? byColor : NightMatchColors.faintLine,
          width: isTop ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 42),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.small,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: NightMatchColors.raisedHigh,
              borderRadius: BorderRadius.circular(MatchRadius.pill),
            ),
            child: Text(
              translatePressGroup(entry.card.group, l10n),
              textAlign: TextAlign.center,
              style: context.matchText.caption.copyWith(fontSize: 11),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              entry.card.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.label,
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Text(
            byText,
            style: context.matchText.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: byColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyStackRow extends StatelessWidget {
  const _EmptyStackRow({required this.slotNumber, required this.pot});

  final int slotNumber;
  final int pot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      height: 40,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card.withValues(alpha: 0.60),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: NightMatchColors.faintLine),
      ),
      child: Row(
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 42),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.small,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: NightMatchColors.raisedHigh,
              borderRadius: BorderRadius.circular(MatchRadius.pill),
            ),
            child: Text(
              isRtl ? '؟' : '?',
              textAlign: TextAlign.center,
              style: context.matchText.caption.copyWith(fontSize: 11),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.highPressEmptySlotLabel(slotNumber, pot),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.matchText.caption.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
