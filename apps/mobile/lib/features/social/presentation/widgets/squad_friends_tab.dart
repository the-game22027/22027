import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/presentation/widgets/squad_friend_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Friends tab body on `SquadScreen`: requests shortcut + loading/error/empty/loaded list.
class SquadFriendsTab extends StatelessWidget {
  const SquadFriendsTab({
    required this.incomingCount,
    required this.friendsState,
    required this.onOpenRequests,
    required this.onOpenSearch,
    required this.onOpenProfile,
    required this.onRetry,
    this.onPlayWithFriend,
    super.key,
  });

  final int incomingCount;
  final AsyncValue<SocialPage<ConnectedUser>> friendsState;
  final VoidCallback onOpenRequests;
  final VoidCallback onOpenSearch;
  final ValueChanged<String> onOpenProfile;
  final VoidCallback onRetry;
  final ValueChanged<PublicUser>? onPlayWithFriend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SquadRequestsRow(
          label: l10n.squadRequestsRow,
          incomingCount: incomingCount,
          onTap: onOpenRequests,
        ),
        const SizedBox(height: MatchSpacing.medium + 2),
        switch (friendsState) {
          AsyncData(:final value) when value.items.isEmpty => EmptyState(
            title: l10n.squadEmptyTitle,
            message: l10n.squadEmptyMessage,
            action: AmberButton(
              label: l10n.squadSearchTooltip,
              onPressed: onOpenSearch,
            ),
          ),
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.squadFriendsSection(value.items.length),
                style: context.matchText.caption.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: MatchSpacing.small),
              for (final friend in value.items) ...[
                SquadFriendRow(
                  user: friend.user,
                  onTap: () => onOpenProfile(friend.user.id),
                  onPlayWith: onPlayWithFriend == null
                      ? null
                      : () => onPlayWithFriend!(friend.user),
                ),
                const SizedBox(height: MatchSpacing.small),
              ],
            ],
          ),
          AsyncError(:final error) => ErrorCard(
            title: l10n.squadTitle,
            message: describeErrorForUser(error, l10n),
            retryLabel: l10n.tryAgainButton,
            onRetry: onRetry,
          ),
          _ => const LoadingCards(count: 3),
        },
      ],
    );
  }
}
