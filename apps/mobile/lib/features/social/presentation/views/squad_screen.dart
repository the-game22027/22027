import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/presentation/widgets/squad_friend_row.dart';
import 'package:the_game/features/social/social_routes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Squad tab root (`Squad.dc.html`): friend requests shortcut, friends list, and search trigger.
class SquadScreen extends ConsumerWidget {
  const SquadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final friendsState = ref.watch(friendsProvider);
    final incomingRequests = ref.watch(
      friendRequestsProvider(FriendRequestDirection.incoming),
    );
    final incomingCount = incomingRequests.asData?.value.items.length ?? 0;
    // Keep the title well below PitchWorld's floodlight lamps (y = 61).
    final topClearance = math.max(
      MediaQuery.paddingOf(context).top + MatchSpacing.large,
      MatchSpacing.huge * 2 + MatchSpacing.medium,
    );

    return Scaffold(
      backgroundColor: NightMatchColors.pitchNight,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PitchWorld(presence: WorldPresence.faint),
          ListView(
            padding: EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.screenGutter,
              topClearance,
              MatchSpacing.screenGutter,
              MatchSpacing.huge,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.squadTitle,
                      style: context.matchText.headlineLarge,
                    ),
                  ),
                  Material(
                    color: NightMatchColors.raised,
                    shape: const CircleBorder(),
                    child: IconButton(
                      key: const Key('squad-open-search'),
                      tooltip: l10n.squadSearchTooltip,
                      constraints: const BoxConstraints.tightFor(
                        width: MatchSizes.touchTarget,
                        height: MatchSizes.touchTarget,
                      ),
                      icon: const Icon(
                        Icons.person_add_alt_1_outlined,
                        color: NightMatchColors.ink,
                      ),
                      onPressed: () => context.push(squadSearchRoute),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MatchSpacing.large),
              SquadRequestsRow(
                label: l10n.squadRequestsRow,
                incomingCount: incomingCount,
                onTap: () => context.push(squadRequestsRoute),
              ),
              const SizedBox(height: MatchSpacing.large),
              switch (friendsState) {
                AsyncData(:final value) when value.items.isEmpty => EmptyState(
                  title: l10n.squadEmptyTitle,
                  message: l10n.squadEmptyMessage,
                  action: AmberButton(
                    label: l10n.squadSearchTooltip,
                    onPressed: () => context.push(squadSearchRoute),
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
                        onTap: () =>
                            context.push(squadPlayerRoute(friend.user.id)),
                      ),
                      const SizedBox(height: MatchSpacing.small),
                    ],
                  ],
                ),
                AsyncError(:final error) => ErrorCard(
                  title: l10n.squadTitle,
                  message: describeErrorForUser(error, l10n),
                  retryLabel: l10n.tryAgainButton,
                  onRetry: () => ref.invalidate(friendsProvider),
                ),
                _ => const LoadingCards(count: 3),
              },
            ],
          ),
        ],
      ),
    );
  }
}
