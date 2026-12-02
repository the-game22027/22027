import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/presentation/widgets/social_initials.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Display data for a pending room invite shown on `SquadScreen` (`Squad.dc.html`).
/// Passed in from outside until room invites are promoted to `core/`.
class SquadRoomInvite {
  const SquadRoomInvite({required this.hostDisplayName, required this.summary});

  final String hostDisplayName;
  final String summary;
}

/// Pending room invite banner (`Squad.dc.html`: "عزومة مستنياك").
class SquadRoomInviteBanner extends StatelessWidget {
  const SquadRoomInviteBanner({
    required this.invite,
    required this.onJoin,
    required this.onDismiss,
    super.key,
  });

  final SquadRoomInvite invite;
  final VoidCallback? onJoin;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return SolidCard(
      isHighlighted: true,
      radius: MatchRadius.large,
      padding: const EdgeInsetsDirectional.all(MatchSpacing.medium),
      child: Row(
        children: [
          PlayerAvatar(
            initials: initialsForDisplayName(
              invite.hostDisplayName,
              isRtl: isRtl,
            ),
            size: 40,
            isMe: true,
          ),
          const SizedBox(width: MatchSpacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.squadInviteTitle(invite.hostDisplayName),
                  style: context.matchText.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  invite.summary,
                  style: context.matchText.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Material(
            color: NightMatchColors.accent,
            borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
            child: InkWell(
              key: const Key('squad-invite-join'),
              onTap: onJoin,
              borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.medium + 2,
                  ),
                  child: Center(
                    child: Text(
                      l10n.squadInviteJoinButton,
                      style: context.matchText.label.copyWith(
                        color: NightMatchColors.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Material(
            color: NightMatchColors.raised,
            borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
            child: IconButton(
              key: const Key('squad-invite-dismiss'),
              tooltip: l10n.squadInviteDismissTooltip,
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.close,
                size: 18,
                color: NightMatchColors.muted,
              ),
              onPressed: onDismiss,
            ),
          ),
        ],
      ),
    );
  }
}
