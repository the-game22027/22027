import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Accent-ringed avatar at the top of the side menu player card (`SideMenu` artboard).
class SideMenuAvatar extends StatelessWidget {
  const SideMenuAvatar({required this.initials, this.avatarUrl, super.key});

  final String initials;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.raisedHigh,
        shape: BoxShape.circle,
        border: Border.all(color: NightMatchColors.accent, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: NightMatchColors.accent.withValues(alpha: 0.3),
            blurRadius: 18,
          ),
        ],
      ),
      child: SizedBox.square(
        dimension: 60,
        child: Center(
          child: AvatarPhoto(
            url: avatarUrl,
            size: 55,
            fallback: Text(
              initials,
              style: context.matchText.label.copyWith(
                fontSize: 21,
                color: NightMatchColors.accent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
