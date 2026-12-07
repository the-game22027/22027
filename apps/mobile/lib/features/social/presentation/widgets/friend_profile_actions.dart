import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/user_profile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Relationship-aware footer actions on `FriendProfileScreen` (`FriendProfile.dc.html`).
class FriendProfileActions extends StatelessWidget {
  const FriendProfileActions({
    required this.profile,
    required this.isBusy,
    required this.onAddFriend,
    required this.onAcceptRequest,
    required this.onDeclineRequest,
    required this.onCancelRequest,
    required this.onRemoveFriend,
    required this.onBlockUser,
    this.onPlayWith,
    this.onReportAvatar,
    super.key,
  });

  final UserProfile profile;
  final bool isBusy;
  final VoidCallback onAddFriend;
  final VoidCallback onAcceptRequest;
  final VoidCallback onDeclineRequest;
  final VoidCallback onCancelRequest;
  final VoidCallback onRemoveFriend;
  final VoidCallback onBlockUser;
  final VoidCallback? onPlayWith;
  final VoidCallback? onReportAvatar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (profile.relationship == UserRelationship.self) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        switch (profile.relationship) {
          UserRelationship.none => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccentButton(
                key: const Key('profile-add-friend'),
                label: l10n.friendsAddButton,
                onPressed: isBusy ? null : onAddFriend,
              ),
              const SizedBox(height: MatchSpacing.small + 2),
              _OutlinedBlockButton(
                label: l10n.friendsBlockButton,
                onPressed: isBusy ? null : onBlockUser,
              ),
            ],
          ),
          UserRelationship.requestSent => Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  key: const Key('profile-cancel-request'),
                  label: l10n.friendsCancelRequestButton,
                  onPressed: isBusy ? null : onCancelRequest,
                ),
              ),
              const SizedBox(width: MatchSpacing.small + 2),
              Expanded(
                child: _OutlinedBlockButton(
                  label: l10n.friendsBlockButton,
                  onPressed: isBusy ? null : onBlockUser,
                ),
              ),
            ],
          ),
          UserRelationship.requestReceived => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccentButton(
                key: const Key('profile-accept-request'),
                label: l10n.friendsAcceptButton,
                onPressed: isBusy ? null : onAcceptRequest,
              ),
              const SizedBox(height: MatchSpacing.small + 2),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      key: const Key('profile-decline-request'),
                      label: l10n.friendsDeclineButton,
                      onPressed: isBusy ? null : onDeclineRequest,
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.small + 2),
                  Expanded(
                    child: _OutlinedBlockButton(
                      label: l10n.friendsBlockButton,
                      onPressed: isBusy ? null : onBlockUser,
                    ),
                  ),
                ],
              ),
            ],
          ),
          UserRelationship.friends => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccentButton(
                key: const Key('profile-play-with'),
                label: l10n.friendsPlayWithButton,
                onPressed: isBusy ? null : onPlayWith,
              ),
              const SizedBox(height: MatchSpacing.small + 2),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      key: const Key('profile-remove-friend'),
                      label: l10n.friendsRemoveButton,
                      onPressed: isBusy ? null : onRemoveFriend,
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.small + 2),
                  Expanded(
                    child: _OutlinedBlockButton(
                      label: l10n.friendsBlockButton,
                      onPressed: isBusy ? null : onBlockUser,
                    ),
                  ),
                ],
              ),
            ],
          ),
          _ => const SizedBox.shrink(),
        },
        const SizedBox(height: MatchSpacing.small + 2),
        Text(
          l10n.friendsBlockExplanation,
          textAlign: TextAlign.center,
          style: context.matchText.caption.copyWith(height: 1.6),
        ),
        if (onReportAvatar != null) ...[
          const SizedBox(height: MatchSpacing.tiny),
          TextButton.icon(
            key: const Key('profile-report-avatar'),
            onPressed: isBusy ? null : onReportAvatar,
            icon: const AppIcon(
              AppIcons.flag,
              size: 14,
              color: NightMatchColors.muted,
            ),
            label: Text(
              l10n.avatarReportButton,
              style: context.matchText.caption.copyWith(
                fontSize: 13,
                color: NightMatchColors.muted,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _OutlinedBlockButton extends StatelessWidget {
  const _OutlinedBlockButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MatchSizes.buttonHeight,
    child: OutlinedButton(
      key: const Key('profile-block-user'),
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: NightMatchColors.wrong,
        side: BorderSide(color: NightMatchColors.wrong.withValues(alpha: 0.5)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MatchRadius.medium),
        ),
      ),
      child: Text(
        label,
        style: context.matchText.label.copyWith(color: NightMatchColors.wrong),
      ),
    ),
  );
}
