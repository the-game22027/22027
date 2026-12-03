import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/widgets/social_initials.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A user search result row with relationship-aware action button (`FriendSearch.dc.html`).
class FriendSearchRow extends StatelessWidget {
  const FriendSearchRow({
    required this.user,
    required this.relationship,
    required this.isBusy,
    required this.onOpenProfile,
    required this.onActionPressed,
    super.key,
  });

  final PublicUser user;
  final UserRelationship relationship;
  final bool isBusy;
  final VoidCallback onOpenProfile;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final username = user.username?.trim() ?? '';

    return SolidCard(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: 10,
      ),
      radius: MatchRadius.medium,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              key: Key('search-user-${user.id}'),
              onTap: onOpenProfile,
              borderRadius: BorderRadius.circular(MatchRadius.small),
              child: Row(
                children: [
                  PlayerAvatar(
                    initials: initialsForDisplayName(
                      user.displayName,
                      isRtl: isRtl,
                    ),
                    size: 38,
                  ),
                  const SizedBox(width: MatchSpacing.medium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName,
                          style: context.matchText.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (username.isNotEmpty) ...[
                          const SizedBox(height: 1),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '@$username',
                              style: context.matchText.caption,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          _RelationshipActionButton(
            userId: user.id,
            relationship: relationship,
            isBusy: isBusy,
            l10n: l10n,
            onPressed: onActionPressed,
          ),
        ],
      ),
    );
  }
}

class _RelationshipActionButton extends StatelessWidget {
  const _RelationshipActionButton({
    required this.userId,
    required this.relationship,
    required this.isBusy,
    required this.l10n,
    required this.onPressed,
  });

  final String userId;
  final UserRelationship relationship;
  final bool isBusy;
  final AppLocalizations l10n;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground, borderColor) = switch (relationship) {
      UserRelationship.friends => (
        l10n.friendsAddedStatus,
        NightMatchColors.raised,
        NightMatchColors.right,
        Colors.transparent,
      ),
      UserRelationship.requestSent => (
        l10n.friendsRequestSentBadge,
        NightMatchColors.raised,
        NightMatchColors.muted,
        Colors.transparent,
      ),
      UserRelationship.requestReceived => (
        l10n.friendsAcceptShort,
        NightMatchColors.accent,
        NightMatchColors.onAccent,
        Colors.transparent,
      ),
      _ => (
        l10n.friendsAddButton,
        Colors.transparent,
        NightMatchColors.accent,
        NightMatchColors.accent.withValues(alpha: 0.6),
      ),
    };

    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MatchRadius.small),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        key: Key('search-action-$userId'),
        onTap: isBusy ? null : onPressed,
        borderRadius: BorderRadius.circular(MatchRadius.small),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.medium,
            ),
            child: Center(
              child: Text(
                label,
                style: context.matchText.label.copyWith(
                  fontSize: 13,
                  color: foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
