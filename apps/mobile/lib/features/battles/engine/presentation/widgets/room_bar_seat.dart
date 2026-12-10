import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// One player on the [RoomBar]: initials, points, a tick once they handed in, a white ring while
/// the reveal is on them.
class RoomBarSeat {
  const RoomBarSeat({
    required this.initials,
    this.avatarUrl,
    required this.name,
    required this.score,
    this.isMe = false,
    this.hasTick = false,
    this.isLit = false,
  });

  final String initials;
  final String? avatarUrl;
  final String name;
  final int score;
  final bool isMe;
  final bool hasTick;
  final bool isLit;
}

/// Avatar + score + optional submitted tick for one [RoomBarSeat].
class RoomBarSeatView extends StatelessWidget {
  const RoomBarSeatView({required this.seat, super.key});

  final RoomBarSeat seat;

  @override
  Widget build(BuildContext context) {
    final color = seat.isMe ? NightMatchColors.accent : NightMatchColors.rival;
    return Semantics(
      label: '${seat.name}, ${seat.score}',
      child: SizedBox(
        width: 40,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: NightMatchColors.raisedHigh,
                    border: Border.all(
                      color: seat.isLit ? NightMatchColors.ink : color,
                      width: seat.isLit ? 2 : 1.5,
                    ),
                    boxShadow: seat.isLit
                        ? [
                            BoxShadow(
                              color: NightMatchColors.ink.withValues(
                                alpha: 0.55,
                              ),
                              blurRadius: 14,
                            ),
                          ]
                        : null,
                  ),
                  child: AvatarPhoto(
                    url: seat.avatarUrl,
                    size: seat.isLit ? 30 : 31,
                    fallback: Padding(
                      padding: const EdgeInsets.all(4),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          seat.initials,
                          maxLines: 1,
                          style: context.matchText.label.copyWith(
                            fontSize: 11,
                            color: color,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${seat.score}',
                  style: context.matchText.digits.copyWith(
                    fontSize: 12,
                    height: 1,
                    color: color,
                  ),
                ),
              ],
            ),
            if (seat.hasTick)
              PositionedDirectional(
                top: -3,
                end: 0,
                child: Container(
                  width: 14,
                  height: 14,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: NightMatchColors.right,
                  ),
                  child: const AppIcon(
                    AppIcons.check,
                    size: 8,
                    color: NightMatchColors.pitchNight,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
