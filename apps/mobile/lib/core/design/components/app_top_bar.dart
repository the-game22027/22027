import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/app_top_bar_buttons.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The fixed top bar of the tabs (artboard `TopBar`): the logo and "ذا جيم" at the start, the
/// player's avatar at the end, which opens the side menu.
///
/// A solid bar right under the status bar (PO, 2026-11-29): the tab scrolls under it and is hidden
/// there, never shown through it.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    required this.initials,
    required this.onAvatarPressed,
    required this.onNotificationsPressed,
    required this.language,
    required this.onLanguagePressed,
    this.hasNews = false,
    super.key,
  });

  /// Height of the bar under the status bar.
  static const barHeight = 60.0;

  /// The full height on this phone: the status bar plus [barHeight]. Tabs start below it.
  static double heightOf(BuildContext context) =>
      MediaQuery.paddingOf(context).top + barHeight;

  final String initials;
  final VoidCallback onAvatarPressed;

  /// The bell: the notifications page is not built yet, so the shell only says so for now.
  final VoidCallback onNotificationsPressed;

  /// The app's language now; the button beside the bell switches to the other one.
  final AppLanguage language;
  final VoidCallback onLanguagePressed;

  /// A red dot on the avatar: requests or invites are waiting.
  final bool hasNews;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: NightMatchColors.pitchNight,
        border: Border(bottom: BorderSide(color: NightMatchColors.faintLine)),
      ),
      child: SizedBox(
        height: heightOf(context),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            top: MediaQuery.paddingOf(context).top,
            start: MatchSpacing.large,
            end: MatchSpacing.large,
          ),
          child: Row(
            children: [
              const _LogoAndName(),
              const Spacer(),
              TopBarLanguageButton(
                // Shows the language a tap switches to.
                label: language == AppLanguage.arabic ? 'EN' : 'ع',
                tooltip: l10n.sideMenuLanguage,
                onPressed: onLanguagePressed,
              ),
              TopBarBellButton(
                tooltip: l10n.notificationsTooltip,
                onPressed: onNotificationsPressed,
              ),
              const SizedBox(width: 2),
              TopBarAvatarButton(
                initials: initials,
                hasNews: hasNews,
                tooltip: l10n.sideMenuOpenButton,
                onPressed: onAvatarPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoAndName extends StatelessWidget {
  const _LogoAndName();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          color: NightMatchColors.accent,
          borderRadius: BorderRadius.circular(MatchRadius.small + 2),
          boxShadow: [
            BoxShadow(
              color: NightMatchColors.accent.withValues(alpha: 0.35),
              blurRadius: 14,
            ),
          ],
        ),
        child: const SizedBox.square(
          dimension: 36,
          child: AppIcon(
            AppIcons.ballHeavy,
            size: 22,
            color: NightMatchColors.onAccent,
          ),
        ),
      ),
      const SizedBox(width: MatchSpacing.medium - 2),
      Text(
        AppLocalizations.of(context).appTitle,
        style: context.matchText.headlineLarge.copyWith(
          fontSize: 26,
          height: 1,
        ),
      ),
    ],
  );
}
