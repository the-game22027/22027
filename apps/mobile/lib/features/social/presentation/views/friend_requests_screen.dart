import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/social_actions_view_model.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/presentation/widgets/friend_requests_content.dart';
import 'package:the_game/features/social/presentation/widgets/social_offline_check.dart';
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
    final showOfflineBanner = firstError != null && isOfflineError(firstError);

    return Scaffold(
      backgroundColor: NightMatchColors.pitchNight,
      body: Column(
        children: [
          if (showOfflineBanner)
            SafeArea(
              bottom: false,
              child: OfflineBanner(message: l10n.friendsOfflineBanner),
            ),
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
                  : FriendRequestsContent(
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
