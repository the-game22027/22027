import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/user_profile.dart';
import 'package:the_game/features/social/presentation/widgets/social_initials.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Centered avatar, display name, username, and relationship pill (`FriendProfile.dc.html`).
class FriendProfileHero extends StatelessWidget {
  const FriendProfileHero({required this.profile, super.key});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final username = profile.user.username?.trim() ?? '';
    final ringColor = profile.relationship == UserRelationship.self
        ? NightMatchColors.amber
        : NightMatchColors.rival;

    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: NightMatchColors.raisedHigh,
            border: Border.all(color: ringColor, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            initialsForDisplayName(profile.user.displayName, isRtl: isRtl),
            style: context.matchText.title.copyWith(fontSize: 26),
          ),
        ),
        const SizedBox(height: MatchSpacing.medium),
        Text(
          profile.user.displayName,
          style: context.matchText.title.copyWith(fontSize: 24),
          textAlign: TextAlign.center,
        ),
        if (username.isNotEmpty) ...[
          const SizedBox(height: MatchSpacing.tiny),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '@$username',
              style: context.matchText.body.copyWith(
                fontSize: 14,
                color: NightMatchColors.muted,
              ),
            ),
          ),
        ],
        if (_relationshipPill(profile.relationship, l10n) case final pill?) ...[
          const SizedBox(height: MatchSpacing.small),
          pill,
        ],
      ],
    );
  }
}

Pill? _relationshipPill(UserRelationship relationship, AppLocalizations l10n) =>
    switch (relationship) {
      UserRelationship.friends => Pill(
        label: l10n.friendsAddedStatus,
        color: NightMatchColors.right,
      ),
      UserRelationship.requestSent => Pill(
        label: l10n.friendsRequestSentBadge,
        color: NightMatchColors.muted,
      ),
      UserRelationship.requestReceived => Pill(
        label: l10n.friendsRequestReceivedBadge,
        color: NightMatchColors.amber,
      ),
      _ => null,
    };
