import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/pull_to_refresh.dart';
import 'package:the_game/core/design/components/sliding_segments.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/components/world_icon_button.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/simple_worlds.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/core/session/player_profile_reload_request.dart';
import 'package:the_game/features/social/domain/models/social_codes.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/presentation/widgets/squad_friends_tab.dart';
import 'package:the_game/features/social/presentation/widgets/squad_room_invite_banner.dart';
import 'package:the_game/features/social/social_routes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

enum SquadTab { friends, leagues }

/// Squad tab root (`Squad.dc.html`, `SquadLeagues.dc.html`): room invite banner,
/// requests and search as icon buttons by the title, the sliding "صحابي (n)" / "الدوريات" switch,
/// and the friends list.
class SquadScreen extends ConsumerStatefulWidget {
  const SquadScreen({
    this.initialTab = SquadTab.friends,
    this.roomInvite,
    this.onJoinRoomInvite,
    this.onDismissRoomInvite,
    this.onPlayWithFriend,
    super.key,
  });

  final SquadTab initialTab;
  final SquadRoomInvite? roomInvite;
  final VoidCallback? onJoinRoomInvite;
  final VoidCallback? onDismissRoomInvite;
  final ValueChanged<PublicUser>? onPlayWithFriend;

  @override
  ConsumerState<SquadScreen> createState() => _SquadScreenState();
}

class _SquadScreenState extends ConsumerState<SquadScreen> {
  late SquadTab _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final friendsState = ref.watch(friendsProvider);
    final incomingRequests = ref.watch(
      friendRequestsProvider(FriendRequestDirection.incoming),
    );
    final incomingCount = incomingRequests.asData?.value.items.length ?? 0;
    final offlineError = friendsState.error;
    final showOfflineBanner =
        offlineError != null && isOfflineError(offlineError);
    // The shell's top padding already clears the top bar.
    final topClearance = MediaQuery.paddingOf(context).top + MatchSpacing.large;

    return Scaffold(
      backgroundColor: NightMatchColors.pitchNight,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const SimpleWorldView(SimpleWorld.linkedDots),
          Column(
            children: [
              if (showOfflineBanner)
                SafeArea(
                  bottom: false,
                  child: OfflineBanner(message: l10n.friendsOfflineBanner),
                ),
              Expanded(
                child: PullToRefresh(
                  onRefresh: () async {
                    ref
                      ..read(
                        playerProfileReloadRequestProvider.notifier,
                      ).requestReload()
                      ..invalidate(friendsProvider)
                      ..invalidate(
                        friendRequestsProvider(FriendRequestDirection.incoming),
                      )
                      ..invalidate(
                        friendRequestsProvider(FriendRequestDirection.outgoing),
                      );
                    await ref.read(friendsProvider.future);
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsetsDirectional.fromSTEB(
                      MatchSpacing.screenGutter,
                      showOfflineBanner ? MatchSpacing.large : topClearance,
                      MatchSpacing.screenGutter,
                      MediaQuery.paddingOf(context).bottom + MatchSpacing.large,
                    ),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.squadTitle,
                              style: context.matchText.pageTitle,
                            ),
                          ),
                          // Requests and search side by side, both icons (PO, 2026-12-01).
                          WorldIconButton(
                            key: const Key('squad-open-requests'),
                            icon: AppIcons.people,
                            tooltip: l10n.squadRequestsRow,
                            badgeCount: incomingCount,
                            onPressed: () => context.push(squadRequestsRoute),
                          ),
                          const SizedBox(width: MatchSpacing.small),
                          WorldIconButton(
                            key: const Key('squad-open-search'),
                            icon: AppIcons.userPlus,
                            tooltip: l10n.squadSearchTooltip,
                            onPressed: () => context.push(squadSearchRoute),
                          ),
                        ],
                      ),
                      if (widget.roomInvite case final invite?) ...[
                        const SizedBox(height: MatchSpacing.medium + 2),
                        SquadRoomInviteBanner(
                          invite: invite,
                          onJoin: widget.onJoinRoomInvite,
                          onDismiss: widget.onDismissRoomInvite,
                        ),
                      ],
                      const SizedBox(height: MatchSpacing.medium + 2),
                      SlidingSegments<SquadTab>(
                        options: [
                          (
                            SquadTab.friends,
                            switch (friendsState.asData?.value.items.length) {
                              final count? when count > 0 =>
                                l10n.squadTabFriendsWithCount(count),
                              _ => l10n.squadTabFriends,
                            },
                          ),
                          (SquadTab.leagues, l10n.squadTabLeagues),
                        ],
                        selected: _tab,
                        onSelected: (next) => setState(() => _tab = next),
                      ),
                      const SizedBox(height: MatchSpacing.medium + 2),
                      if (_tab == SquadTab.leagues)
                        EmptyState(
                          title: l10n.squadLeaguesEmptyTitle,
                          message: l10n.squadLeaguesEmptyMessage,
                        )
                      else
                        SquadFriendsTab(
                          friendsState: friendsState,
                          onOpenSearch: () => context.push(squadSearchRoute),
                          onOpenProfile: (id) =>
                              context.push(squadPlayerRoute(id)),
                          onRetry: () => ref.invalidate(friendsProvider),
                          onPlayWithFriend: widget.onPlayWithFriend,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
