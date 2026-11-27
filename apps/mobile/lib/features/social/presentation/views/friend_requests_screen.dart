import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/social_actions_view_model.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/presentation/widgets/incoming_friend_request_row.dart';
import 'package:the_game/features/social/presentation/widgets/outgoing_friend_request_row.dart';
import 'package:the_game/features/social/social_routes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Incoming and outgoing friend requests (`FriendRequests.dc.html`).
class FriendRequestsScreen extends ConsumerWidget {
  const FriendRequestsScreen({super.key});

  Future<void> _runSocialAction(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      await action();
    } on Object catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(describeErrorForUser(error, l10n))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isBusy = ref.watch(socialActionsViewModelProvider);
    final incomingState = ref.watch(
      friendRequestsProvider(FriendRequestDirection.incoming),
    );
    final outgoingState = ref.watch(
      friendRequestsProvider(FriendRequestDirection.outgoing),
    );
    final notifier = ref.read(socialActionsViewModelProvider.notifier);

    final isLoading = incomingState.isLoading || outgoingState.isLoading;
    final firstError = incomingState.error ?? outgoingState.error;

    return Scaffold(
      backgroundColor: NightMatchColors.pitchNight,
      body: Column(
        children: [
          ScreenHeader(title: l10n.friendsRequestsTitle),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                MatchSpacing.screenGutter,
                MatchSpacing.tiny,
                MatchSpacing.screenGutter,
                MatchSpacing.huge,
              ),
              child: isLoading && firstError == null
                  ? const LoadingCards(count: 3)
                  : firstError != null
                  ? ErrorCard(
                      title: l10n.friendsRequestsTitle,
                      message: describeErrorForUser(firstError, l10n),
                      retryLabel: l10n.tryAgainButton,
                      onRetry: () {
                        ref
                          ..invalidate(
                            friendRequestsProvider(
                              FriendRequestDirection.incoming,
                            ),
                          )
                          ..invalidate(
                            friendRequestsProvider(
                              FriendRequestDirection.outgoing,
                            ),
                          );
                      },
                    )
                  : _RequestsContent(
                      incoming: incomingState.asData?.value.items ?? const [],
                      outgoing: outgoingState.asData?.value.items ?? const [],
                      isBusy: isBusy,
                      onOpenProfile: (userId) =>
                          context.push(squadPlayerRoute(userId)),
                      onAccept: (id) => _runSocialAction(
                        context,
                        () => notifier.acceptFriendRequest(id),
                      ),
                      onDecline: (id) => _runSocialAction(
                        context,
                        () => notifier.declineFriendRequest(id),
                      ),
                      onCancel: (id, addresseeUserId) => _runSocialAction(
                        context,
                        () => notifier.cancelFriendRequest(
                          id,
                          addresseeUserId: addresseeUserId,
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

class _RequestsContent extends StatelessWidget {
  const _RequestsContent({
    required this.incoming,
    required this.outgoing,
    required this.isBusy,
    required this.onOpenProfile,
    required this.onAccept,
    required this.onDecline,
    required this.onCancel,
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
