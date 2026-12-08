import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/presentation/view_models/network_state.dart';
import 'package:the_game/features/social/presentation/widgets/network_incoming_card.dart';
import 'package:the_game/features/social/presentation/widgets/network_outgoing_card.dart';
import 'package:the_game/features/social/presentation/widgets/network_states.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Renders loading, error, empty, or incoming/outgoing request lists for `NetworkScreen`.
/// Room-mates and suggestions stay hidden until their backend endpoints exist (`NetworkNext.dc.html`).
class NetworkRequestsSections extends StatelessWidget {
  const NetworkRequestsSections({
    required this.state,
    required this.onRetry,
    required this.onOpenProfile,
    required this.onAccept,
    required this.onDecline,
    required this.onCancel,
    required this.onPlayWithAccepted,
    super.key,
  });

  final NetworkState state;
  final VoidCallback onRetry;
  final ValueChanged<String> onOpenProfile;
  final ValueChanged<String> onAccept;
  final ValueChanged<String> onDecline;
  final void Function(String requestId, String addresseeUserId) onCancel;
  final ValueChanged<PublicUser> onPlayWithAccepted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final incoming = state.displayedIncomingWithAccepted;
    final outgoing = state.displayedOutgoing;
    final hasAny = incoming.isNotEmpty || outgoing.isNotEmpty;

    if (state.isLoadingRequests && !hasAny && state.requestsError == null) {
      return const NetworkLoadingSkeletons();
    }
    if (state.requestsError != null && !hasAny) {
      return ErrorCard(
        title: l10n.networkTitle,
        message: describeErrorForUser(state.requestsError!, l10n),
        retryLabel: l10n.tryAgainButton,
        onRetry: onRetry,
      );
    }
    if (!hasAny) return const NetworkEmptyView();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (incoming.isNotEmpty) ...[
          NetworkSectionHeading(
            title: l10n.networkIncomingHeading,
            count: state.pendingIncomingCount,
            countColor: NightMatchColors.accent,
          ),
          const SizedBox(height: MatchSpacing.small),
          for (var index = 0; index < incoming.length; index++) ...[
            if (index > 0) const SizedBox(height: MatchSpacing.small),
            NetworkIncomingCard(
              request: incoming[index],
              isBusy: state.isActionInProgress,
              isAccepted: state.acceptedRequestIds.contains(incoming[index].id),
              onOpenProfile: () => onOpenProfile(incoming[index].from.id),
              onAccept: () => onAccept(incoming[index].id),
              onDecline: () => onDecline(incoming[index].id),
              onPlayWith: () => onPlayWithAccepted(incoming[index].from),
            ),
          ],
          if (outgoing.isNotEmpty) const SizedBox(height: 16),
        ],
        if (outgoing.isNotEmpty) ...[
          NetworkSectionHeading(
            title: l10n.networkOutgoingHeading,
            count: outgoing.length,
            countColor: NightMatchColors.muted,
          ),
          const SizedBox(height: MatchSpacing.small),
          for (var index = 0; index < outgoing.length; index++) ...[
            if (index > 0) const SizedBox(height: MatchSpacing.small),
            NetworkOutgoingCard(
              request: outgoing[index],
              isBusy: state.isActionInProgress,
              onOpenProfile: () => onOpenProfile(outgoing[index].to.id),
              onCancel: () =>
                  onCancel(outgoing[index].id, outgoing[index].to.id),
            ),
          ],
        ],
      ],
    );
  }
}
