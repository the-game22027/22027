import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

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

/// The top of a room battle screen (artboard `RoomBar`): the game, the round and the room code,
/// then every player in a row, me first in accent. Shared by the room games (EXCLUSIVE, IMPOSTER).
class RoomBar extends StatelessWidget {
  const RoomBar({
    required this.gameName,
    required this.roundLabel,
    required this.seats,
    this.roomCode,
    super.key,
  });

  final String gameName;
  final String roundLabel;
  final List<RoomBarSeat> seats;
  final String? roomCode;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.large,
        MatchSpacing.small,
        MatchSpacing.large,
        0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: gameName,
                    children: [
                      TextSpan(
                        text: ' · $roundLabel',
                        style: context.matchText.caption.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                  style: context.matchText.label.copyWith(fontSize: 13),
                ),
              ),
              if (roomCode != null)
                Text.rich(
                  TextSpan(
                    text: '${AppLocalizations.of(context).exclusiveRoomWord} ',
                    children: [
                      TextSpan(
                        text: roomCode,
                        style: context.matchText.digits.copyWith(
                          fontSize: 11,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  style: context.matchText.caption.copyWith(fontSize: 11),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [for (final seat in seats) _SeatAvatar(seat: seat)],
          ),
        ],
      ),
    ),
  );
}

class _SeatAvatar extends StatelessWidget {
  const _SeatAvatar({required this.seat});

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
                    fallback: Text(
                      seat.initials,
                      style: context.matchText.label.copyWith(
                        fontSize: 11,
                        color: color,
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
