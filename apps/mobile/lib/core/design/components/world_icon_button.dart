import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A round icon button of a top bar over a world (back, how to play): a faint glass disc with a
/// thin icon. A tap does the action; a long press shows [tooltip], so the bar stays free of text
/// pills (PO, 2026-11-30).
class WorldIconButton extends StatelessWidget {
  const WorldIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final AppIcons icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    excludeFromSemantics: true,
    child: Semantics(
      button: true,
      label: tooltip,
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
            // Centered, so the icon keeps its own size inside the disc.
            child: Center(
              child: AppIcon(icon, size: 20, color: NightMatchColors.ink),
            ),
          ),
        ),
      ),
    ),
  );
}
