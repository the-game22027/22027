import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game/core/design/components/pull_to_refresh.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/components/tab_title.dart';
import 'package:the_game/core/design/icons/world_arts.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/worlds/art_world.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/session/player_profile_reload_request.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/presentation/view_models/squad_bench_selection.dart';
import 'package:the_game/features/social/presentation/widgets/squad_bench_seat.dart';
import 'package:the_game/features/social/presentation/widgets/squad_bench_section.dart';
import 'package:the_game/features/social/presentation/widgets/squad_group_games_section.dart';
import 'package:the_game/features/social/presentation/widgets/squad_header.dart';
import 'package:the_game/features/social/presentation/widgets/squad_room_actions.dart';
import 'package:the_game/features/social/presentation/widgets/squad_room_invite_banner.dart';
import 'package:the_game/features/social/social_routes.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Squad tab root (`SquadNext.dc.html`, `SquadNextEmpty.dc.html`): dugout world,
/// optional room invite banner, horizontal friends bench with live room picking,
/// party games with group-size readiness chips, room CTAs, and squad leagues.
class SquadScreen extends ConsumerWidget {
  const SquadScreen({
    this.roomInvite,
    this.onJoinRoomInvite,
    this.onDismissRoomInvite,
    this.presenceByUserId = const {},
    this.onOpenDiscover,
    this.onOpenProfile,
    this.onOpenGame,
    this.onShowGameGuide,
    this.onCreateRoom,
    this.onJoinWithCode,
    super.key,
  });

  final SquadRoomInvite? roomInvite;
  final VoidCallback? onJoinRoomInvite;
  final VoidCallback? onDismissRoomInvite;
  final Map<String, SquadBenchStatus> presenceByUserId;
  final VoidCallback? onOpenDiscover;
  final ValueChanged<String>? onOpenProfile;
  final void Function(GameType gameType, List<String> inviteUserIds)?
  onOpenGame;
  final ValueChanged<GameType>? onShowGameGuide;
  final ValueChanged<List<String>>? onCreateRoom;
  final VoidCallback? onJoinWithCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final friendsState = ref.watch(friendsProvider);
    final pickedIds = ref.watch(squadBenchSelectionProvider);
    final friends = friendsState.asData?.value.items ?? const [];
    final activePickedIds = [
      for (final friend in friends)
        if (pickedIds.contains(friend.user.id) &&
            _isFriendSelectable(friend.user.id))
          friend.user.id,
    ];
    final playerCount = 1 + activePickedIds.length;
    final offlineError = friendsState.error;
    final showOfflineBanner =
        offlineError != null && isOfflineError(offlineError);
    final padding = MediaQuery.paddingOf(context);
    void openDiscover() {
      if (onOpenDiscover case final handler?) {
        handler();
      } else {
        context.go(AppRoutes.network);
      }
    }

    void openProfile(String id) {
      if (onOpenProfile case final handler?) {
        handler(id);
      } else {
        context.push(squadPlayerRoute(id));
      }
    }

    return WorldScaffold(
      reservesFloodlightBand: false,
      world: const ArtWorld(WorldArts.dugout),
      body: Column(
        children: [
          if (showOfflineBanner)
            SafeArea(
              bottom: false,
              child: OfflineBanner(message: l10n.friendsOfflineBanner),
            ),
          Expanded(
            child: PullToRefresh(
              edgeOffset: showOfflineBanner ? 0 : padding.top,
              onRefresh: () async {
                ref
                  ..read(
                    playerProfileReloadRequestProvider.notifier,
                  ).requestReload()
                  ..invalidate(friendsProvider);
                await ref.read(friendsProvider.future);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsetsDirectional.fromSTEB(
                  MatchSpacing.screenGutter,
                  showOfflineBanner
                      ? TabTitle.gapUnderTopBar
                      : TabTitle.topPaddingOf(context),
                  MatchSpacing.screenGutter,
                  math.max(padding.bottom + MatchSpacing.extraLarge, 128),
                ),
                children: [
                  SquadHeader(onOpenDiscover: openDiscover),
                  if (roomInvite case final invite?) ...[
                    const SizedBox(height: 18),
                    SquadRoomInviteBanner(
                      invite: invite,
                      onJoin: onJoinRoomInvite,
                      onDismiss: onDismissRoomInvite,
                    ),
                  ],
                  const SizedBox(height: 18),
                  SquadBenchSection(
                    friendsState: friendsState,
                    pickedFriendIds: pickedIds,
                    presenceByUserId: presenceByUserId,
                    onToggleFriend: (id) => ref
                        .read(squadBenchSelectionProvider.notifier)
                        .toggle(id),
                    onOpenProfile: openProfile,
                    onOpenDiscover: openDiscover,
                    onRetry: () => ref.invalidate(friendsProvider),
                  ),
                  const SizedBox(height: 18),
                  SquadGroupGamesSection(
                    playerCount: playerCount,
                    onOpenGame: (g) => onOpenGame?.call(g, activePickedIds),
                    onShowGameGuide: (g) => onShowGameGuide?.call(g),
                  ),
                  const SizedBox(height: 18),
                  SquadRoomActions(
                    playerCount: playerCount,
                    onCreateRoom: () => onCreateRoom?.call(activePickedIds),
                    onJoinWithCode: () => onJoinWithCode?.call(),
                  ),
                  const SizedBox(height: 18),
                  const SquadLeaguesSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isFriendSelectable(String userId) {
    final presence =
        presenceByUserId[userId]?.presence ?? SquadBenchPresence.unknown;
    return presence == SquadBenchPresence.online ||
        presence == SquadBenchPresence.unknown;
  }
}
