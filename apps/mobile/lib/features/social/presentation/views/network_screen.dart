import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/design/components/pull_to_refresh.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/worlds/art_world.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/session/player_profile_reload_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/network_view_model.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/presentation/view_models/squad_bench_selection.dart';
import 'package:the_game/features/social/presentation/widgets/network_requests_sections.dart';
import 'package:the_game/features/social/presentation/widgets/network_search_field.dart';
import 'package:the_game/features/social/presentation/widgets/network_search_results.dart';
import 'package:the_game/features/social/presentation/widgets/network_squad_summary_card.dart';
import 'package:the_game/features/social/presentation/widgets/network_states.dart';
import 'package:the_game/features/social/social_routes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Discover tab root (`NetworkNext.dc.html`): stands world, player search, incoming
/// requests (accepting keeps the row in its "نزل الشلة ✓ · العب معاه" state), outgoing
/// requests, and a bottom summary card linking back to Squad.
///
/// "كانوا معاك في أوضة" and "ممكن تعرفهم" stay hidden until their backend endpoints exist.
class NetworkScreen extends ConsumerStatefulWidget {
  const NetworkScreen({this.onOpenProfile, this.onOpenSquad, super.key});

  final ValueChanged<String>? onOpenProfile;
  final VoidCallback? onOpenSquad;

  @override
  ConsumerState<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends ConsumerState<NetworkScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      ref.read(networkViewModelProvider.notifier).updateSearchQuery(trimmed);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      ref.read(networkViewModelProvider.notifier).updateSearchQuery(trimmed);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    ref.read(networkViewModelProvider.notifier).clearSearch();
  }

  void _openProfile(String userId) {
    final handler = widget.onOpenProfile;
    handler != null
        ? handler(userId)
        : context.push(networkPlayerRoute(userId));
  }

  void _openSquad() {
    final handler = widget.onOpenSquad;
    handler != null ? handler() : context.go(AppRoutes.squad);
  }

  void _playWithAccepted(PublicUser user) {
    ref.read(squadBenchSelectionProvider.notifier).pick(user.id);
    _openSquad();
  }

  Future<void> _runAction(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      TopNotice.show(context, describeErrorForUser(error, l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(networkViewModelProvider);
    final viewModel = ref.read(networkViewModelProvider.notifier);
    final padding = MediaQuery.paddingOf(context);

    return WorldScaffold(
      reservesFloodlightBand: false,
      world: const ArtWorld(WorldArts.stands),
      body: PullToRefresh(
        edgeOffset: padding.top,
        onRefresh: () async {
          ref
            ..read(playerProfileReloadRequestProvider.notifier).requestReload()
            ..read(networkViewModelProvider.notifier).refreshRequests();
          await ref.read(
            friendRequestsProvider(FriendRequestDirection.incoming).future,
          );
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.fromSTEB(
            MatchSpacing.screenGutter,
            padding.top + MatchSpacing.tiny,
            MatchSpacing.screenGutter,
            math.max(padding.bottom + MatchSpacing.extraLarge, 128),
          ),
          children: [
            Text(l10n.networkTitle, style: context.matchText.pageTitle),
            const SizedBox(height: 2),
            Text(
              l10n.networkSubtitle,
              style: context.matchText.caption.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 14),
            NetworkSearchField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              onClear: _clearSearch,
            ),
            if (state.isOffline) ...[
              const SizedBox(height: 14),
              const NetworkOfflineBanner(),
            ],
            if (state.searchQuery.length == 1) ...[
              const SizedBox(height: MatchSpacing.small),
              Text(
                l10n.friendsSearchShortHint,
                style: context.matchText.caption.copyWith(fontSize: 13),
              ),
            ],
            const SizedBox(height: 16),
            if (state.hasMinimumSearchQuery)
              NetworkSearchResults(
                state: state,
                onRetry: viewModel.retrySearch,
                onOpenProfile: _openProfile,
                onSendRequest: (user) =>
                    _runAction(() => viewModel.sendFriendRequest(user.id)),
                onAcceptRequest: (id) =>
                    _runAction(() => viewModel.acceptFriendRequest(id)),
              )
            else ...[
              NetworkRequestsSections(
                state: state,
                onRetry: viewModel.refreshRequests,
                onOpenProfile: _openProfile,
                onAccept: (id) =>
                    _runAction(() => viewModel.acceptFriendRequest(id)),
                onDecline: (id) =>
                    _runAction(() => viewModel.declineFriendRequest(id)),
                onCancel: (id, addresseeUserId) => _runAction(
                  () => viewModel.cancelFriendRequest(
                    id,
                    addresseeUserId: addresseeUserId,
                  ),
                ),
                onPlayWithAccepted: _playWithAccepted,
              ),
              if (state.friends.isNotEmpty) ...[
                const SizedBox(height: 16),
                NetworkSquadSummaryCard(
                  friends: state.friends,
                  onOpenSquad: _openSquad,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
