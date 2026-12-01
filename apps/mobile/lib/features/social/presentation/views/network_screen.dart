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
import 'package:the_game/core/session/player_profile_reload_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/network_view_model.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/presentation/widgets/network_requests_sections.dart';
import 'package:the_game/features/social/presentation/widgets/network_search_field.dart';
import 'package:the_game/features/social/presentation/widgets/network_search_results.dart';
import 'package:the_game/features/social/presentation/widgets/network_states.dart';
import 'package:the_game/features/social/social_routes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Network / Discover tab root (`Network.dc.html`): stands world, player search,
/// incoming requests (accept/decline), and outgoing requests (cancel).
///
/// Suggestions are intentionally omitted until the backend adds a suggestions endpoint
/// (artboard note: never fake suggestions).
class NetworkScreen extends ConsumerStatefulWidget {
  const NetworkScreen({this.onOpenProfile, super.key});

  final ValueChanged<String>? onOpenProfile;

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
    if (handler != null) {
      handler(userId);
    } else {
      context.push(networkPlayerRoute(userId));
    }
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
        edgeOffset: MediaQuery.paddingOf(context).top,
        onRefresh: () async {
          ref
            ..read(playerProfileReloadRequestProvider.notifier).requestReload()
            ..invalidate(
              friendRequestsProvider(FriendRequestDirection.incoming),
            )
            ..invalidate(
              friendRequestsProvider(FriendRequestDirection.outgoing),
            )
            ..invalidate(networkViewModelProvider);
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
            const SizedBox(height: 14),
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
            else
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
              ),
          ],
        ),
      ),
    );
  }
}
