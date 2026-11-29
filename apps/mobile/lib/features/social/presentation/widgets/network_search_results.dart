import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/network_state.dart';
import 'package:the_game/features/social/presentation/widgets/friend_search_row.dart';
import 'package:the_game/features/social/presentation/widgets/network_states.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live search results rendered inside `NetworkScreen` once the player types 2+ characters.
class NetworkSearchResults extends StatelessWidget {
  const NetworkSearchResults({
    required this.state,
    required this.onRetry,
    required this.onOpenProfile,
    required this.onSendRequest,
    required this.onAcceptRequest,
    super.key,
  });

  final NetworkState state;
  final VoidCallback onRetry;
  final ValueChanged<String> onOpenProfile;
  final ValueChanged<PublicUser> onSendRequest;
  final ValueChanged<String> onAcceptRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final results = state.searchResults;
    if (results == null) return const SizedBox.shrink();

    return switch (results) {
      AsyncData(:final value) when value.isEmpty => EmptyState(
        title: l10n.friendsSearchEmptyTitle,
        message: l10n.friendsSearchEmpty,
      ),
      AsyncData(:final value) => Column(
        key: const Key('network-search-results'),
        children: [
          for (var index = 0; index < value.length; index++) ...[
            if (index > 0) const SizedBox(height: MatchSpacing.small),
            _buildRow(value[index]),
          ],
        ],
      ),
      AsyncError(:final error) => ErrorCard(
        title: l10n.networkTitle,
        message: describeErrorForUser(error, l10n),
        retryLabel: l10n.tryAgainButton,
        onRetry: onRetry,
      ),
      _ => const NetworkLoadingSkeletons(count: 3),
    };
  }

  Widget _buildRow(PublicUser user) {
    final incomingId = state.incomingRequestIdsByUserId[user.id];
    final relationship = state.friendIds.contains(user.id)
        ? UserRelationship.friends
        : incomingId != null
        ? UserRelationship.requestReceived
        : state.outgoingUserIds.contains(user.id)
        ? UserRelationship.requestSent
        : UserRelationship.none;

    return FriendSearchRow(
      user: user,
      relationship: relationship,
      isBusy: state.isActionInProgress,
      onOpenProfile: () => onOpenProfile(user.id),
      onActionPressed: switch (relationship) {
        UserRelationship.none => () => onSendRequest(user),
        UserRelationship.requestReceived => () => onAcceptRequest(incomingId!),
        _ => null,
      },
    );
  }
}
