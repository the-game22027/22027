import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A round icon button of a top bar over a world (back, how to play): a faint glass disc with a
/// thin icon. A tap does the action; a long press shows [tooltip], so the bar stays free of text
/// pills (PO, 2026-11-30).
class WorldIconButton extends StatelessWidget {
  const WorldIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badgeCount = 0,
    super.key,
  });

  final AppIcons icon;
  final String tooltip;
  final VoidCallback onPressed;

  /// Above zero, an accent count sits on the disc's top corner (waiting friend requests).
  final int badgeCount;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    excludeFromSemantics: true,
    child: Semantics(
      button: true,
      label: badgeCount > 0 ? '$tooltip ($badgeCount)' : tooltip,
      excludeSemantics: true,
      child: Material(
        color: NightMatchColors.ink.withValues(alpha: 0.06),
        shape: const CircleBorder(
          side: BorderSide(color: NightMatchColors.line),
        ),
        child: InkResponse(
          onTap: onPressed,
          containedInkWell: true,
          customBorder: const CircleBorder(),
          highlightShape: BoxShape.circle,
          child: SizedBox.square(
            dimension: MatchSizes.touchTarget,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Centered, so the icon keeps its own size inside the disc.
                Center(
                  child: AppIcon(icon, size: 20, color: NightMatchColors.ink),
                ),
                if (badgeCount > 0)
                  PositionedDirectional(
                    top: -4,
                    end: -4,
                    child: _CountBadge(count: badgeCount),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 5),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: NightMatchColors.accent,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      border: Border.all(color: NightMatchColors.pitchNight, width: 2),
    ),
    child: Text(
      count > 9 ? '9+' : '$count',
      style: context.matchText.digits.copyWith(
        fontSize: 11,
        color: NightMatchColors.onAccent,
      ),
    ),
  );
}
