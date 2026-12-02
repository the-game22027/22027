import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Turn indicator pill inside `MinesTurnHeader`.
class MinesTurnPill extends StatelessWidget {
  const MinesTurnPill({required this.isMyTurn, required this.label, super.key});

  final bool isMyTurn;
  final String label;

  @override
  Widget build(BuildContext context) {
    final fg = isMyTurn ? NightMatchColors.onAccent : NightMatchColors.rival;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isMyTurn ? NightMatchColors.accent : NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.medium,
          vertical: 6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: context.matchText.label.copyWith(fontSize: 13, color: fg),
            ),
          ],
        ),
      ),
    );
  }
}

/// Detector toggle button inside `MinesTurnHeader` (`MinesPlay.dc.html`).
class MinesDetectorButton extends StatelessWidget {
  const MinesDetectorButton({
    required this.usesLeft,
    required this.costSeconds,
    required this.isArmed,
    required this.onPressed,
    super.key,
  });

  final int usesLeft;
  final int costSeconds;
  final bool isArmed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canUse = usesLeft > 0;
    final label = !canUse
        ? l10n.minesDetectorUsed
        : isArmed
        ? l10n.minesDetectorCancel
        : l10n.minesDetectorButton(costSeconds);
    final fg = isArmed
        ? NightMatchColors.onAccent
        : canUse
        ? NightMatchColors.yellowCard
        : NightMatchColors.muted;
    final edge = !canUse
        ? NightMatchColors.chalk.withValues(alpha: 0.10)
        : isArmed
        ? NightMatchColors.yellowCard
        : NightMatchColors.yellowCard.withValues(alpha: 0.45);

    return Material(
      color: isArmed ? NightMatchColors.yellowCard : NightMatchColors.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        side: BorderSide(color: edge, width: isArmed ? 1.5 : 1),
      ),
      child: InkWell(
        key: const Key('mines-detector-toggle'),
        onTap: canUse ? onPressed : null,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.radar_rounded, size: 16, color: fg),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: context.matchText.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Private mines strip ("ألغامك (ليك بس)") shown only to you during turns.
class MinesPrivateStrip extends StatelessWidget {
  const MinesPrivateStrip({required this.mines, super.key});

  final List<MineRef> mines;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: MatchSpacing.small,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(
          color: NightMatchColors.chalk.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        children: [
          Text(
            l10n.minesMyMinesStrip,
            style: context.matchText.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(width: MatchSpacing.small),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.end,
              children: [
                for (final mine in mines)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: mine.hasExploded
                          ? NightMatchColors.raised
                          : NightMatchColors.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(MatchRadius.pill),
                      border: Border.all(
                        color: mine.hasExploded
                            ? NightMatchColors.wrong.withValues(alpha: 0.45)
                            : NightMatchColors.accent.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      child: Text(
                        mine.player.name,
                        style: context.matchText.caption.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: mine.hasExploded
                              ? NightMatchColors.muted
                              : NightMatchColors.accent,
                          decoration: mine.hasExploded
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
