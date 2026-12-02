import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The "شيلها" button of `HexMyPick`: accent outline, filled while clear mode is on; a muted note
/// once the clear is used ([onTap] null).
class HexClearButton extends StatelessWidget {
  const HexClearButton({
    required this.label,
    required this.isActive,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isUsed = onTap == null;
    final color = isUsed
        ? NightMatchColors.muted
        : isActive
        ? NightMatchColors.onAccent
        : NightMatchColors.accent;
    return Material(
      color: isActive ? NightMatchColors.accent : NightMatchColors.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        side: BorderSide(
          color: isUsed
              ? NightMatchColors.faintLine
              : NightMatchColors.accent.withValues(alpha: isActive ? 1 : 0.55),
          width: isUsed ? 1 : 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!isUsed) ...[
                AppIcon(AppIcons.hexBlocked, size: 18, color: color),
                const SizedBox(width: MatchSpacing.small),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: context.matchText.label.copyWith(
                    fontSize: isUsed ? 12.5 : 14,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
