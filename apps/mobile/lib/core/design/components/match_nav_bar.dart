import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/nav_tab_button.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The four tabs of the app, in reading order around the center button. حسابي is no longer a tab:
/// it lives in the side menu behind the avatar of the top bar (UI overhaul, PO 2026-11-29).
enum AppTab { matches, ranking, squad, network }

/// The floating bottom bar (artboard `NavNext`): الماتشات · الترتيب · العب · الشلة · اكتشف. The center button is
/// an action, not a tab: it opens the arena full screen (`docs/design/README.md`).
class MatchNavBar extends StatelessWidget {
  const MatchNavBar({
    required this.currentTab,
    required this.onTabSelected,
    required this.onPlayPressed,
    super.key,
  });

  final AppTab currentTab;
  final ValueChanged<AppTab> onTabSelected;
  final VoidCallback onPlayPressed;

  static const _barHeight = 64.0;
  static const _bottomGap = 22.0;
  static const _playButtonSize = 48.0;

  /// How far the button rises above the bar: highlighted, not oversized (PO, 2026-11-29).
  static const _playButtonRise = 12.0;

  /// How much of the screen bottom the bar covers on this phone; tabs keep their content above it.
  static double coveredHeightOf(BuildContext context) =>
      _barHeight + _bottomGap + MediaQuery.paddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    Widget tab(AppTab value, AppIcons icon, String label) => Expanded(
      child: NavTabButton(
        icon: icon,
        label: label,
        isSelected: value == currentTab,
        onTap: () => onTabSelected(value),
      ),
    );
    return SizedBox(
      height: _barHeight + _bottomGap + _playButtonRise + bottomInset,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: 10,
              end: 10,
              bottom: _bottomGap + bottomInset,
            ),
            child: Container(
              height: _barHeight,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: NightMatchColors.card.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: NightMatchColors.faintLine),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x73000000),
                    blurRadius: 30,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  tab(
                    AppTab.matches,
                    AppIcons.navMatches,
                    l10n.commonTabMatches,
                  ),
                  tab(
                    AppTab.ranking,
                    AppIcons.navRanking,
                    l10n.commonTabRanking,
                  ),
                  _PlayLabel(label: l10n.commonTabPlay, onTap: onPlayPressed),
                  tab(AppTab.squad, AppIcons.navSquad, l10n.commonTabSquad),
                  tab(
                    AppTab.network,
                    AppIcons.navNetwork,
                    l10n.commonTabNetwork,
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            bottom:
                _bottomGap +
                bottomInset +
                _barHeight +
                _playButtonRise -
                _playButtonSize,
            child: _PlayButton(
              label: l10n.commonTabPlay,
              onPressed: onPlayPressed,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onPressed,
      child: Column(
        children: [
          Container(
            width: MatchNavBar._playButtonSize,
            height: MatchNavBar._playButtonSize,
            decoration: BoxDecoration(
              color: NightMatchColors.amber,
              shape: BoxShape.circle,
              border: Border.all(color: NightMatchColors.pitchNight, width: 4),
              boxShadow: [
                BoxShadow(
                  color: NightMatchColors.amber.withValues(alpha: 0.45),
                  blurRadius: 18,
                ),
              ],
            ),
            child: const AppIcon(
              AppIcons.ball,
              size: 26,
              color: NightMatchColors.onAmber,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The title under the play button, like the other tabs' titles, in amber.
class _PlayLabel extends StatelessWidget {
  const _PlayLabel({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 10),
            child: Text(
              label,
              style: context.matchText.caption.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: NightMatchColors.amber,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
