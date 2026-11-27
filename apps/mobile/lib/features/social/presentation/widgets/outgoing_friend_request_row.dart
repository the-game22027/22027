import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/presentation/widgets/social_initials.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Outgoing friend request row with Cancel button (`FriendRequests.dc.html`).
class OutgoingFriendRequestRow extends StatelessWidget {
  const OutgoingFriendRequestRow({
    required this.request,
    required this.isBusy,
    required this.onOpenProfile,
    required this.onCancel,
    super.key,
  });

  final FriendRequest request;
  final bool isBusy;
  final VoidCallback onOpenProfile;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return SolidCard(
      key: Key('outgoing-request-${request.id}'),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: 10,
      ),
      radius: MatchRadius.medium,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onOpenProfile,
              borderRadius: BorderRadius.circular(MatchRadius.small),
              child: Row(
                children: [
                  PlayerAvatar(
                    initials: initialsForDisplayName(
                      request.to.displayName,
                      isRtl: isRtl,
                    ),
                    size: 38,
                  ),
                  const SizedBox(width: MatchSpacing.small + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.to.displayName,
                          style: context.matchText.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          l10n.friendsPendingReply,
                          style: context.matchText.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Material(
            color: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(MatchRadius.small),
              side: const BorderSide(color: NightMatchColors.line),
            ),
            child: InkWell(
              key: Key('cancel-request-${request.id}'),
              onTap: isBusy ? null : onCancel,
              borderRadius: BorderRadius.circular(MatchRadius.small),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 36),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.medium,
                  ),
                  child: Center(
                    child: Text(
                      l10n.friendsCancelButton,
                      style: context.matchText.label.copyWith(
                        fontSize: 13,
                        color: NightMatchColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
