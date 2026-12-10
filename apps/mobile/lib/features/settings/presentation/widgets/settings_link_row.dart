import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A tappable link row inside a `SolidCard` on `SettingsScreen` (`Settings.dc.html`).
class SettingsLinkRow extends StatelessWidget {
  const SettingsLinkRow({
    required this.label,
    required this.onTap,
    this.detail,
    this.labelColor,
    this.showChevron = true,
    super.key,
  });

  final String label;
  final String? detail;
  final Color? labelColor;
  final bool showChevron;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: MatchSizes.touchTarget),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.large,
            vertical: MatchSpacing.medium + 2,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: context.matchText.body.copyWith(
                    fontWeight: FontWeight.w500,
                    color: labelColor ?? NightMatchColors.ink,
                  ),
                ),
              ),
              if (detail case final text?) ...[
                Text(
                  text,
                  style: context.matchText.caption.copyWith(fontSize: 13),
                ),
                if (showChevron) const SizedBox(width: MatchSpacing.small),
              ],
              if (showChevron)
                Transform.flip(
                  flipX: true,
                  child: const AppIcon(
                    AppIcons.chevronStart,
                    size: 18,
                    color: NightMatchColors.muted,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
