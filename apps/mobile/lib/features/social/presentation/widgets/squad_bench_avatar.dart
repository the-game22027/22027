import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Presence state for a friend on the Squad bench (ADR-0029).
/// Defaults to [unknown] until the server sends live presence.
enum SquadBenchPresence { online, inRoom, offline, unknown }

/// Optional live presence attached to a bench friend.
class SquadBenchStatus {
  const SquadBenchStatus({
    this.presence = SquadBenchPresence.unknown,
    this.lastSeenLabel,
  });

  final SquadBenchPresence presence;
  final String? lastSeenLabel;
}

const double squadBenchSeatWidth = 68;
const double squadBenchAvatarSize = 56;

/// Circular avatar for a friend seat with optional picked check badge and presence dot.
class SquadBenchFriendAvatar extends StatelessWidget {
  const SquadBenchFriendAvatar({
    required this.initials,
    required this.picked,
    required this.presence,
    this.avatarUrl,
    super.key,
  });

  final String initials;
  final String? avatarUrl;
  final bool picked;
  final SquadBenchPresence presence;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: squadBenchAvatarSize,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: squadBenchAvatarSize,
          height: squadBenchAvatarSize,
          decoration: BoxDecoration(
            color: picked
                ? NightMatchColors.accent.withValues(alpha: 0.14)
                : NightMatchColors.raised,
            shape: BoxShape.circle,
            border: Border.all(
              color: picked
                  ? NightMatchColors.accent
                  : presence == SquadBenchPresence.inRoom
                  ? NightMatchColors.rival.withValues(alpha: 0.6)
                  : NightMatchColors.chalk.withValues(alpha: 0.14),
              width: 2,
            ),
            boxShadow: picked
                ? [
                    BoxShadow(
                      color: NightMatchColors.accent.withValues(alpha: 0.30),
                      blurRadius: 16,
                    ),
                  ]
                : null,
          ),
          padding: const EdgeInsets.all(2),
          alignment: Alignment.center,
          child: AvatarPhoto(
            url: avatarUrl,
            size: squadBenchAvatarSize - 8,
            fallback: Padding(
              padding: const EdgeInsets.all(4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  initials,
                  style: context.matchText.label.copyWith(
                    fontSize: 15,
                    color: picked
                        ? NightMatchColors.accent
                        : NightMatchColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (picked) const _PickedCheckBadge(),
        if (presence != SquadBenchPresence.unknown)
          _PresenceDot(presence: presence),
      ],
    ),
  );
}

class _PickedCheckBadge extends StatelessWidget {
  const _PickedCheckBadge();

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: -3,
    end: -3,
    child: Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: NightMatchColors.accent,
        shape: BoxShape.circle,
        border: Border.all(color: NightMatchColors.pitchNight, width: 2),
      ),
      alignment: Alignment.center,
      child: const AppIcon(
        AppIcons.checkHeavy,
        size: 11,
        color: NightMatchColors.onAccent,
      ),
    ),
  );
}

class _PresenceDot extends StatelessWidget {
  const _PresenceDot({required this.presence});

  final SquadBenchPresence presence;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    bottom: 0,
    start: 0,
    child: Container(
      width: 13,
      height: 13,
      decoration: BoxDecoration(
        color: switch (presence) {
          SquadBenchPresence.online => NightMatchColors.right,
          SquadBenchPresence.inRoom => NightMatchColors.rival,
          SquadBenchPresence.offline ||
          SquadBenchPresence.unknown => NightMatchColors.disabled,
        },
        shape: BoxShape.circle,
        border: Border.all(color: NightMatchColors.pitchNight, width: 2.5),
      ),
    ),
  );
}
