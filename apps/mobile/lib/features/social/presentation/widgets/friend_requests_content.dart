import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/presentation/widgets/incoming_friend_request_row.dart';
import 'package:the_game/features/social/presentation/widgets/outgoing_friend_request_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Loaded incoming/outgoing sections or empty state for `FriendRequestsScreen`.
class FriendRequestsContent extends StatelessWidget {
  const FriendRequestsContent({
    required this.incoming,
    required this.outgoing,
    required this.isBusy,
    required this.onOpenProfile,
    required this.onAccept,
    required this.onDecline,
    required this.onCancel,
    super.key,
  });

  final List<FriendRequest> incoming;
  final List<FriendRequest> outgoing;
  final bool isBusy;
  final ValueChanged<String> onOpenProfile;
  final ValueChanged<String> onAccept;
  final ValueChanged<String> onDecline;
  final void Function(String requestId, String addresseeUserId) onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (incoming.isEmpty && outgoing.isEmpty) {
      return EmptyState(
        title: l10n.friendsRequestsEmptyTitle,
        message: l10n.friendsRequestsEmptyMessage,
      );
    }

    return ListView(
      children: [
        if (incoming.isNotEmpty) ...[
          Text(
            l10n.friendsRequestsIncomingHeading(incoming.length),
            style: context.matchText.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: MatchSpacing.small),
          for (final request in incoming) ...[
            IncomingFriendRequestRow(
              request: request,
              isBusy: isBusy,
              onOpenProfile: () => onOpenProfile(request.from.id),
              onAccept: () => onAccept(request.id),
              onDecline: () => onDecline(request.id),
            ),
            const SizedBox(height: MatchSpacing.small),
          ],
          const SizedBox(height: MatchSpacing.medium),
        ],
        if (outgoing.isNotEmpty) ...[
          Text(
            l10n.friendsRequestsOutgoingHeading(outgoing.length),
            style: context.matchText.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: MatchSpacing.small),
          for (final request in outgoing) ...[
            OutgoingFriendRequestRow(
              request: request,
              isBusy: isBusy,
              onOpenProfile: () => onOpenProfile(request.to.id),
              onCancel: () => onCancel(request.id, request.to.id),
            ),
            const SizedBox(height: MatchSpacing.small),
          ],
          const SizedBox(height: MatchSpacing.medium),
        ],
        Text(
          l10n.friendsRequestsDeclineNote,
          style: context.matchText.caption.copyWith(height: 1.6),
        ),
      ],
    );
  }
}
