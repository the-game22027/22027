import 'package:flutter/material.dart';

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
    super.key,
  });

  final String label;
  final String? detail;
  final Color? labelColor;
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
                const SizedBox(width: MatchSpacing.small),
              ],
              const Icon(Icons.chevron_right, color: NightMatchColors.muted),
            ],
          ),
        ),
      ),
    ),
  );
}
