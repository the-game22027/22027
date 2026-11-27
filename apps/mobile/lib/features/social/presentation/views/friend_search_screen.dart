import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/friend_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/social_actions_view_model.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/presentation/widgets/friend_search_input.dart';
import 'package:the_game/features/social/presentation/widgets/friend_search_results.dart';
import 'package:the_game/features/social/presentation/widgets/social_offline_check.dart';
import 'package:the_game/features/social/social_routes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live debounced player search (`FriendSearch.dc.html`).
class FriendSearchScreen extends ConsumerStatefulWidget {
  const FriendSearchScreen({this.initialQuery = '', super.key});

  final String initialQuery;

  @override
  ConsumerState<FriendSearchScreen> createState() => _FriendSearchScreenState();
}

class _FriendSearchScreenState extends ConsumerState<FriendSearchScreen> {
  late final TextEditingController _controller;
  late String _query;
  Timer? _debounce;
  final Map<String, String> _idempotencyKeys = {};
  final Set<String> _sentIds = {};

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _query = widget.initialQuery.trim();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      setState(() => _query = trimmed);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _query = trimmed);
    });
  }

  Future<void> _sendRequest(PublicUser user) async {
    final l10n = AppLocalizations.of(context);
    final key = _idempotencyKeys.putIfAbsent(
      user.id,
      () => 'add-${user.id}-${DateTime.now().microsecondsSinceEpoch}',
    );
    try {
      await ref
          .read(socialActionsViewModelProvider.notifier)
          .sendFriendRequest(user.id, idempotencyKey: key);
      if (mounted) {
        setState(() {
          _sentIds.add(user.id);
          _idempotencyKeys.remove(user.id);
        });
      }
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(describeErrorForUser(error, l10n))),
      );
    }
  }

  Future<void> _acceptRequest(String requestId) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(socialActionsViewModelProvider.notifier)
          .acceptFriendRequest(requestId);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(describeErrorForUser(error, l10n))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isBusy = ref.watch(socialActionsViewModelProvider);
    final friends =
        ref.watch(friendsProvider).asData?.value.items ??
        const <ConnectedUser>[];
    final outgoing =
        ref
            .watch(friendRequestsProvider(FriendRequestDirection.outgoing))
            .asData
            ?.value
            .items ??
        const <FriendRequest>[];
    final incoming =
        ref
            .watch(friendRequestsProvider(FriendRequestDirection.incoming))
            .asData
            ?.value
            .items ??
        const <FriendRequest>[];

    final friendIds = {for (final friend in friends) friend.user.id};
    final outgoingIds = {for (final req in outgoing) req.to.id, ..._sentIds};
    final incomingByUserId = {for (final req in incoming) req.from.id: req.id};
    final resultsState = _query.length >= 2
        ? ref.watch(userSearchProvider(_query))
        : null;
    final searchError = resultsState?.error;
    final showOfflineBanner =
        searchError != null && isOfflineError(searchError);

    return Scaffold(
      backgroundColor: NightMatchColors.pitchNight,
      body: Column(
        children: [
          if (showOfflineBanner)
            SafeArea(
              bottom: false,
              child: OfflineBanner(message: l10n.friendsOfflineBanner),
            ),
          ScreenHeader(title: l10n.friendsSearchTitle),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.screenGutter,
              MatchSpacing.tiny,
              MatchSpacing.screenGutter,
              MatchSpacing.medium,
            ),
            child: FriendSearchInput(
              controller: _controller,
              hintText: l10n.friendsSearchPlaceholder,
              onChanged: _onQueryChanged,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: MatchSpacing.screenGutter,
              ),
              child: FriendSearchResults(
                query: _query,
                resultsState: resultsState,
                friendIds: friendIds,
                outgoingIds: outgoingIds,
                incomingByUserId: incomingByUserId,
                isBusy: isBusy,
                onRetry: () => ref.invalidate(userSearchProvider(_query)),
                onOpenProfile: (id) => context.push(squadPlayerRoute(id)),
                onSendRequest: _sendRequest,
                onAcceptRequest: _acceptRequest,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
