import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The title of the tab and the one control that opens the league sheet (`MainNextB`). The control
/// says what is chosen, and turns accent when something is.
class MatchesTitleRow extends StatelessWidget {
  const MatchesTitleRow({
    required this.chosenCount,
    required this.onOpenFilter,
    super.key,
  });

  final int chosenCount;

  /// Null while the competitions are not loaded: the pill is then shown but does nothing.
  final VoidCallback? onOpenFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isActive = chosenCount > 0;
    final label = isActive
        ? l10n.matchesFilterPillMany(chosenCount)
        : l10n.matchesFilterPillAll;
    final color = isActive ? NightMatchColors.accent : NightMatchColors.ink;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            l10n.matchesHeaderTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.matchText.pageTitle,
          ),
        ),
        const SizedBox(width: MatchSpacing.small),
        Semantics(
          button: true,
          label: l10n.matchesFilterPillLabel,
          excludeSemantics: true,
          // A light text control, no card: the filter icon, what is shown, a down chevron.
          child: PressableSurface(
            borderRadius: BorderRadius.circular(MatchRadius.small),
            onTap: onOpenFilter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: MatchSizes.touchTarget,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIcon(AppIcons.filter, size: 16, color: color),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: context.matchText.label.copyWith(
                        fontSize: 13,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 4),
                    AppIcon(AppIcons.chevronDown, size: 14, color: color),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
