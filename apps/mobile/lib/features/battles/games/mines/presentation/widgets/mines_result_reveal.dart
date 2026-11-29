import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One player's revealed mines section inside `MinesResultView`.
class MinesRevealGroup extends StatelessWidget {
  const MinesRevealGroup({
    required this.title,
    required this.titleColor,
    required this.mines,
    required this.accent,
    super.key,
  });

  final String title;
  final Color titleColor;
  final List<MineRef> mines;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.matchText.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final mine in mines)
              _MineChip(mine: mine, accent: accent, l10n: l10n),
          ],
        ),
      ],
    );
  }
}

class _MineChip extends StatelessWidget {
  const _MineChip({
    required this.mine,
    required this.accent,
    required this.l10n,
  });

  final MineRef mine;
  final Color accent;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final (bg, edge, fg, tag) = mine.hasExploded
        ? (
            NightMatchColors.wrong.withValues(alpha: 0.16),
            NightMatchColors.wrong.withValues(alpha: 0.55),
            NightMatchColors.wrong,
            l10n.minesResultMineTagExploded,
          )
        : mine.wasBuriedByServer
        ? (
            NightMatchColors.raised,
            accent.withValues(alpha: 0.45),
            NightMatchColors.ink,
            l10n.minesResultMineTagAuto,
          )
        : (
            accent.withValues(alpha: 0.12),
            accent.withValues(alpha: 0.45),
            accent,
            l10n.minesResultMineTagIntact,
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: edge),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 10,
          vertical: 5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              mine.player.name,
              style: context.matchText.caption.copyWith(
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              tag,
              style: context.matchText.caption.copyWith(
                fontSize: 10,
                color: fg.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
