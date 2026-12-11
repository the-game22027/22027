import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// One level in [MatchLevelTiles]: its icon, its name and the short caption under the name.
class MatchLevelTile extends StatelessWidget {
  const MatchLevelTile({
    required this.icon,
    required this.name,
    required this.caption,
    required this.isPicked,
    required this.isEnabled,
    required this.onTap,
    super.key,
  });

  final AppIcons icon;
  final String name;
  final String caption;
  final bool isPicked;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = isPicked ? NightMatchColors.accent : NightMatchColors.ink;
    final color = isEnabled ? tone : NightMatchColors.disabled;
    return Opacity(
      opacity: isEnabled ? 1 : 0.4,
      child: Semantics(
        button: true,
        selected: isPicked,
        enabled: isEnabled,
        label: name,
        child: ExcludeSemantics(
          child: GlassEdge(
            borderRadius: BorderRadius.circular(MatchRadius.medium),
            color: isPicked && isEnabled
                ? Color.alphaBlend(
                    NightMatchColors.accent.withValues(alpha: 0.14),
                    NightMatchColors.raised,
                  )
                : NightMatchColors.raised,
            edgeColor: color,
            child: PressableSurface(
              onTap: isEnabled ? onTap : null,
              borderRadius: BorderRadius.circular(MatchRadius.medium),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.tiny,
                    vertical: MatchSpacing.small,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppIcon(icon, size: 24, color: color),
                      const SizedBox(height: MatchSpacing.tiny),
                      Text(
                        name,
                        maxLines: 1,
                        softWrap: false,
                        textAlign: TextAlign.center,
                        style: context.matchText.label.copyWith(
                          fontSize: 12,
                          height: 1.1,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: MatchSpacing.tiny),
                      Text(
                        caption,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: context.matchText.caption.copyWith(
                          fontSize: 10,
                          height: 1.15,
                          color: isEnabled
                              ? NightMatchColors.muted
                              : NightMatchColors.disabled,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
