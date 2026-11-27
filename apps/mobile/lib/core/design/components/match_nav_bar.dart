import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The four tabs of the app, in reading order around the center button.
enum AppTab { matches, ranking, squad, account }

/// The bottom bar (artboard `Nav`): الماتشات · الترتيب · العب · الشلة · حسابي. The center button is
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

  static const _barHeight = 88.0;
  static const _playButtonSize = 64.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    Widget tab(AppTab value, IconData icon, String label) => Expanded(
      child: _TabButton(
        icon: icon,
        label: label,
        isSelected: value == currentTab,
        onTap: () => onTabSelected(value),
      ),
    );
    return SizedBox(
      height: _barHeight + 30 + bottomInset,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            height: _barHeight + bottomInset,
            padding: EdgeInsetsDirectional.only(
              start: 6,
              end: 6,
              bottom: bottomInset,
            ),
            decoration: const BoxDecoration(
              color: NightMatchColors.card,
              border: Border(top: BorderSide(color: NightMatchColors.line)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                tab(
                  AppTab.matches,
                  Icons.calendar_month_outlined,
                  l10n.commonTabMatches,
                ),
                tab(
                  AppTab.ranking,
                  Icons.leaderboard_outlined,
                  l10n.commonTabRanking,
                ),
                const SizedBox(width: 80),
                tab(AppTab.squad, Icons.groups_outlined, l10n.commonTabSquad),
                tab(
                  AppTab.account,
                  Icons.person_outline_rounded,
                  l10n.commonTabAccount,
                ),
              ],
            ),
          ),
          PositionedDirectional(
            top: 0,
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

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? NightMatchColors.amber : NightMatchColors.muted;
    return Semantics(
      selected: isSelected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 22,
              height: 3,
              decoration: BoxDecoration(
                color: isSelected ? NightMatchColors.amber : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 6),
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 6),
            Text(
              label,
              style: context.matchText.caption.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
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
              border: Border.all(color: NightMatchColors.card, width: 4),
              boxShadow: [
                BoxShadow(
                  color: NightMatchColors.amber.withValues(alpha: 0.45),
                  blurRadius: 18,
                ),
              ],
            ),
            child: const Icon(
              Icons.sports_soccer,
              size: 32,
              color: NightMatchColors.onAmber,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: context.matchText.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: NightMatchColors.ink,
            ),
          ),
        ],
      ),
    ),
  );
}
