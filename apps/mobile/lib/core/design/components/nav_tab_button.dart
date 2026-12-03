import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// One tab. No background of its own (PO, 2026-11-29): the chosen tab only turns its icon and
/// its title accent; the icon gives a small bounce when it becomes the chosen one.
class NavTabButton extends StatelessWidget {
  const NavTabButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.showLabel = true,
    super.key,
  });

  final AppIcons icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  /// False when the bar is shrunk to its icons.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? NightMatchColors.accent : NightMatchColors.muted;
    return Semantics(
      selected: isSelected,
      button: true,
      excludeSemantics: true,
      label: label,
      child: InkResponse(
        onTap: onTap,
        // No press effect on the tabs (PO, 2026-11-29, 2026-12-03): only the icon and the title change.
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              key: ValueKey(isSelected),
              tween: Tween(begin: isSelected ? 0.86 : 1, end: 1),
              duration: const Duration(milliseconds: 320),
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: color),
                duration: const Duration(milliseconds: 200),
                builder: (context, animated, _) =>
                    AppIcon(icon, size: 24, color: animated),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: showLabel
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(top: 4),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: context.matchText.caption.copyWith(
                          fontSize: 11.5,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: color,
                        ),
                        child: Text(label),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
