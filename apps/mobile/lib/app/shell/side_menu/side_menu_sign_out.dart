import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The foot of the menu: sign out as a red outlined button, the version on the other side.
class SideMenuFooter extends StatelessWidget {
  const SideMenuFooter({
    required this.version,
    required this.onSignOut,
    super.key,
  });

  final String version;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final text = context.matchText;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Material(
          color: NightMatchColors.wrong.withValues(alpha: 0.08),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MatchRadius.medium),
            side: BorderSide(
              color: NightMatchColors.wrong.withValues(alpha: 0.35),
            ),
          ),
          child: InkWell(
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(MatchRadius.medium),
            ),
            onTap: onSignOut,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MatchSpacing.medium + 2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppIcon(
                      AppIcons.menuSignOut,
                      size: 22,
                      color: NightMatchColors.wrong,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      AppLocalizations.of(context).sideMenuSignOut,
                      style: text.body.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: NightMatchColors.wrong,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            version,
            style: text.digits.copyWith(
              fontSize: 12,
              color: NightMatchColors.disabled,
            ),
          ),
        ),
      ],
    );
  }
}
