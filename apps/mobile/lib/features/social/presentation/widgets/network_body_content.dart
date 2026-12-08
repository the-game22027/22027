import 'package:flutter/widgets.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/presentation/view_models/network_state.dart';
import 'package:the_game/features/social/presentation/widgets/network_requests_sections.dart';
import 'package:the_game/features/social/presentation/widgets/network_search_results.dart';
import 'package:the_game/features/social/presentation/widgets/network_squad_summary_card.dart';

/// Switches the Discover screen body between live player search results and the
/// incoming/outgoing friend requests plus Squad summary card.
class NetworkBodyContent extends StatelessWidget {
  const NetworkBodyContent({
    required this.state,
    required this.onRetrySearch,
    required this.onRetryRequests,
    required this.onOpenProfile,
    required this.onOpenSquad,
    required this.onSendRequest,
    required this.onAcceptRequest,
    required this.onDeclineRequest,
    required this.onCancelRequest,
    required this.onPlayWithAccepted,
    super.key,
  });

  final NetworkState state;
  final VoidCallback onRetrySearch;
  final VoidCallback onRetryRequests;
  final ValueChanged<String> onOpenProfile;
  final VoidCallback onOpenSquad;
  final ValueChanged<PublicUser> onSendRequest;
  final ValueChanged<String> onAcceptRequest;
  final ValueChanged<String> onDeclineRequest;
  final void Function(String requestId, String addresseeUserId) onCancelRequest;
  final ValueChanged<PublicUser> onPlayWithAccepted;

  @override
  Widget build(BuildContext context) {
    if (state.hasMinimumSearchQuery) {
      return NetworkSearchResults(
        state: state,
        onRetry: onRetrySearch,
        onOpenProfile: onOpenProfile,
        onSendRequest: onSendRequest,
        onAcceptRequest: onAcceptRequest,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NetworkRequestsSections(
          state: state,
          onRetry: onRetryRequests,
          onOpenProfile: onOpenProfile,
          onAccept: onAcceptRequest,
          onDecline: onDeclineRequest,
          onCancel: onCancelRequest,
          onPlayWithAccepted: onPlayWithAccepted,
        ),
        if (state.friends.isNotEmpty) ...[
          const SizedBox(height: 16),
          NetworkSquadSummaryCard(
            friends: state.friends,
            onOpenSquad: onOpenSquad,
          ),
        ],
      ],
    );
  }
}
