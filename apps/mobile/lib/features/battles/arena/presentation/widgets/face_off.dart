import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/match_found_player_card.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/match_found_split_painter.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_player.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Me on the start side, the rival on the other, split like a broadcast graphic.
///
/// Each card slides in from its own side over 300 ms. Reduced motion skips the slide.
/// After I tap ready, only my card says so: the server does not report the rival.
class FaceOff extends StatelessWidget {
  const FaceOff({required this.battle, this.isMySideReady = false, super.key});

  final BattleState battle;
  final bool isMySideReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = findMyPlayer(battle);
    final rival = findRivalPlayer(battle);
    final isRightToLeft = Directionality.of(context) == TextDirection.rtl;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(MatchRadius.large),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: MatchFoundSplitPainter(
                  startColor: matchFoundPanelColor(NightMatchColors.accent),
                  endColor: matchFoundPanelColor(NightMatchColors.rival),
                  isRightToLeft: isRightToLeft,
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _SideSlide(
                    fromStart: true,
                    child: MatchFoundPlayerCard(
                      initials: findInitialsOfName(me?.displayName ?? ''),
                      avatarUrl: me?.avatarUrl,
                      displayName: l10n.battleYou,
                      color: NightMatchColors.accent,
                      readyLabel: isMySideReady
                          ? l10n.battleMatchFoundYouReady
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  child: _SideSlide(
                    fromStart: false,
                    child: MatchFoundPlayerCard(
                      initials: findInitialsOfName(rival?.displayName ?? ''),
                      avatarUrl: rival?.avatarUrl,
                      displayName: rival?.displayName ?? '',
                      color: NightMatchColors.rival,
                      badge: rival?.kind == BattlePlayerKind.bot
                          ? l10n.battleBotBadge
                          : null,
                    ),
                  ),
                ),
              ],
            ),
            const _VersusBadge(),
          ],
        ),
      ),
    );
  }
}

class _SideSlide extends StatelessWidget {
  const _SideSlide({required this.fromStart, required this.child});

  final bool fromStart;
  final Widget child;

  static const duration = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final isRightToLeft = Directionality.of(context) == TextDirection.rtl;
    final towardStart = isRightToLeft ? 1.0 : -1.0;
    final begin = fromStart ? towardStart : -towardStart;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: begin, end: 0),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, dx, child) =>
          FractionalTranslation(translation: Offset(dx, 0), child: child),
      child: child,
    );
  }
}

class _VersusBadge extends StatelessWidget {
  const _VersusBadge();

  @override
  Widget build(BuildContext context) => Container(
    width: 46,
    height: 46,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: NightMatchColors.pitchNight,
      shape: BoxShape.circle,
      border: Border.all(color: NightMatchColors.chalk, width: 2),
    ),
    child: Text(
      'VS',
      style: context.matchText.digits.copyWith(
        fontSize: 16,
        color: NightMatchColors.ink,
      ),
    ),
  );
}
