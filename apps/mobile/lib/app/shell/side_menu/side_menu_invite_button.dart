import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The accent "invite your friends" button, the loudest thing of the menu (`SideMenu` artboard).
class SideMenuInviteButton extends StatelessWidget {
  const SideMenuInviteButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.matchText;
    return Material(
      color: NightMatchColors.accent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.medium + 2,
            ),
            child: Row(
              children: [
                const AppIcon(
                  AppIcons.userPlus,
                  color: NightMatchColors.onAccent,
                ),
                const SizedBox(width: MatchSpacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.sideMenuInvite,
                        style: text.button.copyWith(
                          fontSize: 16,
                          color: NightMatchColors.onAccent,
                        ),
                      ),
                      Text(
                        l10n.sideMenuInviteHint,
                        style: text.caption.copyWith(
                          fontSize: 12,
                          color: NightMatchColors.onAccent.withValues(
                            alpha: 0.75,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
