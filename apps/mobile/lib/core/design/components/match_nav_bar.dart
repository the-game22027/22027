import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:the_game/core/design/components/nav_play_button.dart';
import 'package:the_game/core/design/components/nav_slots.dart';
import 'package:the_game/core/design/components/nav_tab_button.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The four tabs of the app, in reading order around the center button. حسابي is no longer a tab:
/// it lives in the side menu behind the avatar of the top bar (UI overhaul, PO 2026-11-29).
enum AppTab { matches, ranking, squad, network }

/// The floating bottom bar (artboard `NavNext`): الماتشات · الترتيب · العب · الشلة · اكتشف. The center button is
/// an action, not a tab: it opens the arena full screen (`docs/design/README.md`).
class MatchNavBar extends StatefulWidget {
  const MatchNavBar({
    required this.currentTab,
    required this.onTabSelected,
    required this.onPlayPressed,
    this.isCompact = false,
    super.key,
  });

  final AppTab currentTab;
  final ValueChanged<AppTab> onTabSelected;
  final VoidCallback onPlayPressed;

  /// Scrolled down a page: only the icons stay, in a narrower bar of the same height (like a
  /// sports app's dock). The space the bar covers does not change, so the page never jumps.
  final bool isCompact;

  static const _barHeight = 64.0;

  /// Shrunk, the bar keeps its height and narrows (PO, 2026-12-01).
  static const _compactSideMargin = 56.0;
  static const _sideMargin = 10.0;
  static const _shrinkDuration = Duration(milliseconds: 240);
  static const _bottomGap = 22.0;

  /// How far the play button rises above the bar: highlighted, not oversized (PO, 2026-11-29).
  static const playButtonRise = 12.0;

  /// How much of the screen bottom the bar covers on this phone; tabs keep their content above it.
  static double coveredHeightOf(BuildContext context) =>
      _barHeight + _bottomGap + MediaQuery.paddingOf(context).bottom;

  @override
  State<MatchNavBar> createState() => _MatchNavBarState();
}

class _MatchNavBarState extends State<MatchNavBar> {
  double _barWidth = 0;
  NavSlot? _slotUnderFinger;
  bool _hasSlid = false;

  AppTab? _tabOf(NavSlot slot) => switch (slot) {
    NavSlot.matches => AppTab.matches,
    NavSlot.ranking => AppTab.ranking,
    NavSlot.squad => AppTab.squad,
    NavSlot.network => AppTab.network,
    NavSlot.play => null,
  };

  /// Which slot a finger at [localDx] (from the bar's left edge) is over; the bar is mirrored in
  /// Arabic, so the slots count from the right there.
  NavSlot _slotAt(double localDx) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return findNavSlotAt(
      distanceFromStart: isRtl ? _barWidth - localDx : localDx,
      barWidth: _barWidth,
    );
  }

  void _handlePointerDown(PointerDownEvent event) {
    _slotUnderFinger = _slotAt(event.localPosition.dx);
    _hasSlid = false;
    unawaited(HapticFeedback.selectionClick());
  }

  /// Sliding along the bar goes through the tabs it passes over, like swiping between pages. The
  /// play slot is skipped: it only opens if the finger lifts on it.
  void _handlePointerMove(PointerMoveEvent event) {
    final slot = _slotAt(event.localPosition.dx);
    if (slot == _slotUnderFinger) return;
    _slotUnderFinger = slot;
    _hasSlid = true;
    final tab = _tabOf(slot);
    if (tab == null) return;
    unawaited(HapticFeedback.selectionClick());
    widget.onTabSelected(tab);
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_hasSlid && _slotUnderFinger == NavSlot.play) {
      unawaited(HapticFeedback.lightImpact());
      widget.onPlayPressed();
    }
    _slotUnderFinger = null;
    _hasSlid = false;
  }

  void _tapPlay() => widget.onPlayPressed();

  double get _sideMargin => widget.isCompact
      ? MatchNavBar._compactSideMargin
      : MatchNavBar._sideMargin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    Widget tab(AppTab value, AppIcons icon) => Expanded(
      child: NavTabButton(
        icon: icon,
        label: switch (value) {
          AppTab.matches => l10n.commonTabMatches,
          AppTab.ranking => l10n.commonTabRanking,
          AppTab.squad => l10n.commonTabSquad,
          AppTab.network => l10n.commonTabNetwork,
        },
        isSelected: value == widget.currentTab,
        onTap: () => widget.onTabSelected(value),
        showLabel: !widget.isCompact,
      ),
    );
    return SizedBox(
      height: MatchNavBar.coveredHeightOf(context) + MatchNavBar.playButtonRise,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          AnimatedPadding(
            duration: MatchNavBar._shrinkDuration,
            curve: Curves.easeOutCubic,
            padding: EdgeInsetsDirectional.only(
              start: _sideMargin,
              end: _sideMargin,
              bottom: MatchNavBar._bottomGap + bottomInset,
            ),
            child: Listener(
              onPointerDown: _handlePointerDown,
              onPointerMove: _handlePointerMove,
              onPointerUp: _handlePointerUp,
              child: LayoutBuilder(
                builder: (context, box) {
                  _barWidth = box.maxWidth;
                  return AnimatedContainer(
                    duration: MatchNavBar._shrinkDuration,
                    curve: Curves.easeOutCubic,
                    height: MatchNavBar._barHeight,
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 4,
                    ),
                    decoration: BoxDecoration(
                      color: NightMatchColors.card,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: NightMatchColors.faintLine),
                    ),
                    child: Row(
                      children: [
                        tab(AppTab.matches, AppIcons.navMatches),
                        tab(AppTab.ranking, AppIcons.navRanking),
                        NavPlayLabel(
                          label: l10n.commonTabPlay,
                          onTap: _tapPlay,
                          showLabel: !widget.isCompact,
                        ),
                        tab(AppTab.squad, AppIcons.navSquad),
                        tab(AppTab.network, AppIcons.navNetwork),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          AnimatedPositionedDirectional(
            duration: MatchNavBar._shrinkDuration,
            curve: Curves.easeOutCubic,
            bottom:
                MatchNavBar._bottomGap +
                bottomInset +
                MatchNavBar._barHeight +
                MatchNavBar.playButtonRise -
                NavPlayButton.size,
            child: NavPlayButton(
              label: l10n.commonTabPlay,
              onPressed: _tapPlay,
            ),
          ),
        ],
      ),
    );
  }
}
