import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:the_game/core/design/components/nav_play_button.dart';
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
    super.key,
  });

  final AppTab currentTab;
  final ValueChanged<AppTab> onTabSelected;
  final VoidCallback onPlayPressed;

  static const _barHeight = 64.0;
  static const _bottomGap = 22.0;

  /// How far the button rises above the bar: highlighted, not oversized (PO, 2026-11-29).
  static const _playButtonRise = 12.0;

  /// How much of the screen bottom the bar covers on this phone; tabs keep their content above it.
  static double coveredHeightOf(BuildContext context) =>
      _barHeight + _bottomGap + MediaQuery.paddingOf(context).bottom;

  @override
  State<MatchNavBar> createState() => _MatchNavBarState();
}

/// The bar's slots from its start edge, with the play slot in the middle.
enum _Slot { matches, ranking, play, squad, network }

class _MatchNavBarState extends State<MatchNavBar> {
  /// The play slot's width; the four tabs share the rest.
  static const _playSlotWidth = 76.0;
  static const _innerPadding = 4.0;

  double _barWidth = 0;
  _Slot? _slotUnderFinger;
  bool _hasSlid = false;

  AppTab? _tabOf(_Slot slot) => switch (slot) {
    _Slot.matches => AppTab.matches,
    _Slot.ranking => AppTab.ranking,
    _Slot.squad => AppTab.squad,
    _Slot.network => AppTab.network,
    _Slot.play => null,
  };

  /// Which slot a finger at [localDx] (from the bar's left edge) is over; the bar is mirrored in
  /// Arabic, so the slots count from the right there.
  _Slot _slotAt(double localDx) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final fromStart = (isRtl ? _barWidth - localDx : localDx) - _innerPadding;
    final tabWidth = (_barWidth - 2 * _innerPadding - _playSlotWidth) / 4;
    if (fromStart < tabWidth) return _Slot.matches;
    if (fromStart < 2 * tabWidth) return _Slot.ranking;
    if (fromStart < 2 * tabWidth + _playSlotWidth) return _Slot.play;
    if (fromStart < 3 * tabWidth + _playSlotWidth) return _Slot.squad;
    return _Slot.network;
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
    if (_hasSlid && _slotUnderFinger == _Slot.play) {
      unawaited(HapticFeedback.lightImpact());
      widget.onPlayPressed();
    }
    _slotUnderFinger = null;
    _hasSlid = false;
  }

  void _tapPlay() => widget.onPlayPressed();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    Widget tab(AppTab value, AppIcons icon, String label) => Expanded(
      child: NavTabButton(
        icon: icon,
        label: label,
        isSelected: value == widget.currentTab,
        onTap: () => widget.onTabSelected(value),
      ),
    );
    return SizedBox(
      height:
          MatchNavBar._barHeight +
          MatchNavBar._bottomGap +
          MatchNavBar._playButtonRise +
          bottomInset,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: 10,
              end: 10,
              bottom: MatchNavBar._bottomGap + bottomInset,
            ),
            child: Listener(
              onPointerDown: _handlePointerDown,
              onPointerMove: _handlePointerMove,
              onPointerUp: _handlePointerUp,
              child: LayoutBuilder(
                builder: (context, box) {
                  _barWidth = box.maxWidth;
                  return Container(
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
                        NavPlayLabel(
                          label: l10n.commonTabPlay,
                          onTap: _tapPlay,
                        ),
                        tab(
                          AppTab.squad,
                          AppIcons.navSquad,
                          l10n.commonTabSquad,
                        ),
                        tab(
                          AppTab.network,
                          AppIcons.navNetwork,
                          l10n.commonTabNetwork,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          PositionedDirectional(
            bottom:
                MatchNavBar._bottomGap +
                bottomInset +
                MatchNavBar._barHeight +
                MatchNavBar._playButtonRise -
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
