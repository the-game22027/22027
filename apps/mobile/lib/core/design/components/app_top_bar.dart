import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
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
              _AvatarButton(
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
          color: NightMatchColors.amber,
          borderRadius: BorderRadius.circular(MatchRadius.small + 2),
          boxShadow: [
            BoxShadow(
              color: NightMatchColors.amber.withValues(alpha: 0.35),
              blurRadius: 14,
            ),
          ],
        ),
        child: const SizedBox.square(
          dimension: 36,
          child: AppIcon(
            AppIcons.ballHeavy,
            size: 22,
            color: NightMatchColors.onAmber,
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

class _AvatarButton extends StatelessWidget {
  const _AvatarButton({
    required this.initials,
    required this.hasNews,
    required this.tooltip,
    required this.onPressed,
  });

  final String initials;
  final bool hasNews;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    excludeSemantics: true,
    child: InkResponse(
      onTap: onPressed,
      radius: 26,
      child: SizedBox.square(
        dimension: MatchSizes.touchTarget,
        child: Stack(
          alignment: Alignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: NightMatchColors.raisedHigh,
                shape: BoxShape.circle,
                border: Border.all(color: NightMatchColors.amber, width: 2),
              ),
              child: SizedBox.square(
                dimension: 38,
                child: Center(
                  child: Text(
                    initials,
                    style: context.matchText.label.copyWith(
                      color: NightMatchColors.amber,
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
