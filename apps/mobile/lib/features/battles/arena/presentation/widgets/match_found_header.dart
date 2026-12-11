import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The broadcast title and the chip that says whether the match counts for the ranking.
class MatchFoundHeader extends StatelessWidget {
  const MatchFoundHeader({required this.isRoomBattle, super.key});

  final bool isRoomBattle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = isRoomBattle
        ? l10n.battleRoomReadyTitle
        : l10n.battleMatchFoundTitle;
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            maxLines: 1,
            style: context.matchText.headline,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: MatchSpacing.medium),
        MatchFoundKindChip(
          icon: isRoomBattle ? AppIcons.people : AppIcons.trophy,
          label: isRoomBattle
              ? l10n.battleMatchFoundFriendly
              : l10n.battleMatchFoundRanked,
          color: isRoomBattle
              ? NightMatchColors.rival
              : NightMatchColors.accent,
        ),
      ],
    );
  }
}

/// The ranked or friendly chip under the title. Long copy scales down on a narrow phone.
class MatchFoundKindChip extends StatelessWidget {
  const MatchFoundKindChip({
    required this.icon,
    required this.label,
    required this.color,
    super.key,
  });

  final AppIcons icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MatchSpacing.medium,
          vertical: MatchSpacing.small,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(icon, size: 16, color: color),
            const SizedBox(width: MatchSpacing.small),
            Text(
              label,
              style: context.matchText.caption.copyWith(
                color: NightMatchColors.ink,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
