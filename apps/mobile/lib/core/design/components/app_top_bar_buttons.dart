import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

class TopBarBellButton extends StatelessWidget {
  const TopBarBellButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
  });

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
      child: PressableSurface(
        onTap: onPressed,
        isCircle: true,
        child: const SizedBox.square(
          dimension: MatchSizes.touchTarget,
          child: Center(
            child: AppIcon(
              AppIcons.bell,
              size: 22,
              color: NightMatchColors.muted,
            ),
          ),
        ),
      ),
    ),
  );
}

class TopBarAvatarButton extends StatelessWidget {
  const TopBarAvatarButton({
    super.key,
    required this.initials,
    required this.hasNews,
    required this.tooltip,
    required this.onPressed,
    this.avatarUrl,
  });

  final String initials;
  final String? avatarUrl;
  final bool hasNews;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    excludeSemantics: true,
    child: PressableSurface(
      onTap: onPressed,
      isCircle: true,
      child: SizedBox.square(
        dimension: MatchSizes.touchTarget,
        child: Stack(
          alignment: Alignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: NightMatchColors.raisedHigh,
                shape: BoxShape.circle,
                border: Border.all(color: NightMatchColors.accent, width: 2),
              ),
              child: SizedBox.square(
                dimension: 38,
                child: Center(
                  child: AvatarPhoto(
                    url: avatarUrl,
                    size: 34,
                    fallback: Text(
                      initials,
                      style: context.matchText.label.copyWith(
                        color: NightMatchColors.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (hasNews)
              PositionedDirectional(
                top: 3,
                end: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: NightMatchColors.wrong,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: NightMatchColors.pitchNight,
                      width: 2,
                    ),
                  ),
                  child: const SizedBox.square(dimension: 10),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
