import 'package:flutter/material.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/presentation/widgets/social_initials.dart';
import 'package:the_game/features/social/presentation/widgets/squad_bench_avatar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

export 'package:the_game/features/social/presentation/widgets/squad_bench_avatar.dart'
    show
        SquadBenchPresence,
        SquadBenchStatus,
        squadBenchAvatarSize,
        squadBenchSeatWidth;

/// One friend seat on the bench (`SquadNext.dc.html`): tap toggles room selection when
/// available; long-press always opens the friend's profile.
class SquadBenchFriendSeat extends StatelessWidget {
  const SquadBenchFriendSeat({
    required this.user,
    required this.isPicked,
    required this.onTogglePick,
    required this.onOpenProfile,
    this.status = const SquadBenchStatus(),
    super.key,
  });

  final PublicUser user;
  final bool isPicked;
  final VoidCallback onTogglePick;
  final VoidCallback onOpenProfile;
  final SquadBenchStatus status;

  bool get _canPick =>
      status.presence == SquadBenchPresence.online ||
      status.presence == SquadBenchPresence.unknown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final picked = _canPick && isPicked;
    final shortName = user.displayName.trim().split(RegExp(r'\s+')).first;
    final (stateText, stateColor) = _describeState(l10n, picked);

    return Semantics(
      button: true,
      selected: picked,
      label: _semanticLabel(l10n, picked),
      child: Opacity(
        opacity: status.presence == SquadBenchPresence.offline ? 0.5 : 1,
        child: InkWell(
          key: Key('squad-bench-seat-${user.id}'),
          onTap: _canPick ? onTogglePick : onOpenProfile,
          onLongPress: onOpenProfile,
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: squadBenchSeatWidth,
            child: Column(
              children: [
                SquadBenchFriendAvatar(
                  initials: initialsForDisplayName(
                    user.displayName,
                    isRtl: isRtl,
                  ),
                  avatarUrl: user.avatarUrl,
                  picked: picked,
                  presence: status.presence,
                ),
                const SizedBox(height: 6),
                Text(
                  shortName,
                  style: context.matchText.caption.copyWith(
                    fontWeight: FontWeight.w500,
                    color: picked
                        ? NightMatchColors.accent
                        : NightMatchColors.ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (stateText != null)
                  Text(
                    stateText,
                    style: context.matchText.caption.copyWith(
                      fontSize: 10.5,
                      height: 1.2,
                      color: stateColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  (String?, Color) _describeState(AppLocalizations l10n, bool picked) =>
      switch (status.presence) {
        SquadBenchPresence.online => (
          l10n.squadBenchStatusFree,
          NightMatchColors.right,
        ),
        SquadBenchPresence.inRoom => (
          l10n.squadBenchStatusInRoom,
          NightMatchColors.rival,
        ),
        SquadBenchPresence.offline => (
          status.lastSeenLabel,
          NightMatchColors.muted,
        ),
        SquadBenchPresence.unknown =>
          picked
              ? (l10n.squadBenchStatusPicked, NightMatchColors.accent)
              : (null, NightMatchColors.muted),
      };

  String _semanticLabel(AppLocalizations l10n, bool picked) =>
      switch (status.presence) {
        SquadBenchPresence.inRoom => l10n.squadBenchInRoomSemantic(
          user.displayName,
        ),
        SquadBenchPresence.offline => l10n.squadBenchOfflineSemantic(
          user.displayName,
        ),
        SquadBenchPresence.online || SquadBenchPresence.unknown =>
          picked
              ? l10n.squadBenchUnpickSemantic(user.displayName)
              : l10n.squadBenchPickSemantic(user.displayName),
      };
}
