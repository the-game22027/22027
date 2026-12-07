import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_invite.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A friend's invite to their room, on top of any tab (artboard `Invite`).
class RoomInviteBanner extends StatelessWidget {
  const RoomInviteBanner({
    required this.invite,
    required this.onJoin,
    this.isJoining = false,
    super.key,
  });

  final RoomInvite invite;
  final VoidCallback onJoin;
  final bool isJoining;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final games = invite.segments
        .map((segment) => describeGameGuide(segment.gameType, l10n).name)
        .join(' + ');
    final summary = [
      if (games.isNotEmpty) games,
      l10n.roomInviteBannerPlayers(invite.memberCount),
    ].join(' · ');
    // It floats over the shell, outside any page: it brings its own Material for text and ink.
    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: MatchSpacing.medium,
          ),
          decoration: BoxDecoration(
            color: NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.medium),
            border: Border.all(color: NightMatchColors.accent, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: NightMatchColors.pitchNight.withValues(alpha: 0.5),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              PlayerAvatar(
                initials: findInitialsOfName(invite.inviter.displayName),
                avatarUrl: invite.inviter.avatarUrl,
                size: 40,
                isMe: true,
              ),
              const SizedBox(width: MatchSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.roomInviteBannerTitle(invite.inviter.displayName),
                      style: context.matchText.label.copyWith(fontSize: 15),
                    ),
                    Text(
                      summary,
                      style: context.matchText.caption.copyWith(
                        color: NightMatchColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: MatchSpacing.medium),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: NightMatchColors.accent,
                  foregroundColor: NightMatchColors.onAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(MatchSpacing.small),
                  ),
                ),
                onPressed: isJoining ? null : onJoin,
                child: Text(l10n.roomInviteBannerJoin),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
