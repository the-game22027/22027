import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/presentation/widgets/friend_search_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Results list, empty message, loading, or error state for `FriendSearchScreen`.
class FriendSearchResults extends StatelessWidget {
  const FriendSearchResults({
    required this.query,
    required this.resultsState,
    required this.friendIds,
    required this.outgoingIds,
    required this.incomingByUserId,
    required this.isBusy,
    required this.onRetry,
    required this.onOpenProfile,
    required this.onSendRequest,
    required this.onAcceptRequest,
    super.key,
  });

  final String query;
  final AsyncValue<SocialPage<PublicUser>>? resultsState;
  final Set<String> friendIds;
  final Set<String> outgoingIds;
  final Map<String, String> incomingByUserId;
  final bool isBusy;
  final VoidCallback onRetry;
  final ValueChanged<String> onOpenProfile;
  final ValueChanged<PublicUser> onSendRequest;
  final ValueChanged<String> onAcceptRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (query.length < 2 || resultsState == null) {
      return _CenteredHint(l10n.friendsSearchShortHint);
    }

    return switch (resultsState!) {
      AsyncData(:final value) when value.items.isEmpty => _CenteredHint(
        l10n.friendsSearchEmpty,
      ),
      AsyncData(:final value) => ListView.separated(
        padding: const EdgeInsetsDirectional.only(bottom: MatchSpacing.huge),
        itemCount: value.items.length,
        separatorBuilder: (_, _) => const SizedBox(height: MatchSpacing.small),
        itemBuilder: (context, index) {
          final user = value.items[index];
          final incomingId = incomingByUserId[user.id];
          final relation = friendIds.contains(user.id)
              ? UserRelationship.friends
              : incomingId != null
              ? UserRelationship.requestReceived
              : outgoingIds.contains(user.id)
              ? UserRelationship.requestSent
              : UserRelationship.none;
          return FriendSearchRow(
            user: user,
            relationship: relation,
            isBusy: isBusy,
            onOpenProfile: () => onOpenProfile(user.id),
            onActionPressed: switch (relation) {
              UserRelationship.none => () => onSendRequest(user),
              UserRelationship.requestReceived => () => onAcceptRequest(
                incomingId!,
              ),
              _ => null,
            },
          );
        },
      ),
      AsyncError(:final error) => ErrorCard(
        title: l10n.friendsSearchTitle,
        message: describeErrorForUser(error, l10n),
        retryLabel: l10n.tryAgainButton,
        onRetry: onRetry,
      ),
      _ => const LoadingCards(count: 3),
    };
  }
}

class _CenteredHint extends StatelessWidget {
  const _CenteredHint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(top: MatchSpacing.small),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: context.matchText.body.copyWith(color: NightMatchColors.muted),
    ),
  );
}
