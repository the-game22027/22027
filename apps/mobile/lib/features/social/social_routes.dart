import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/routing/root_navigator_key.dart';
import 'package:the_game/features/social/presentation/views/friend_profile_screen.dart';
import 'package:the_game/features/social/presentation/views/friend_requests_screen.dart';
import 'package:the_game/features/social/presentation/views/friend_search_screen.dart';
import 'package:the_game/features/social/presentation/views/network_screen.dart';
import 'package:the_game/features/social/presentation/views/squad_screen.dart';

/// Sub-routes owned by the social feature inside the squad and network tabs.
const squadSearchRoute = '${AppRoutes.squad}/search';
const squadRequestsRoute = '${AppRoutes.squad}/requests';
String squadPlayerRoute(String userId) => '${AppRoutes.squad}/player/$userId';
String networkPlayerRoute(String userId) =>
    '${AppRoutes.network}/player/$userId';

/// Starts a game with a friend; the app router passes the battles feature's action, so this
/// feature never imports battles.
typedef PlayWithFriendAction =
    Future<void> Function(BuildContext context, PublicUser friend);

/// The squad tab (Neon's track, screens-plan §3.3): its root and every screen pushed in it.
List<RouteBase> buildSquadTabRoutes({
  required PlayWithFriendAction playWithFriend,
}) => [
  GoRoute(
    path: AppRoutes.squad,
    builder: (context, state) => SquadScreen(
      onPlayWithFriend: (friend) => playWithFriend(context, friend),
    ),
    routes: [
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: 'search',
        builder: (context, state) => const FriendSearchScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: 'requests',
        builder: (context, state) => const FriendRequestsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: 'player/:userId',
        builder: (context, state) => FriendProfileScreen(
          userId: state.pathParameters['userId']!,
          onPlayWith: (friend) => playWithFriend(context, friend),
        ),
      ),
    ],
  ),
];

/// The Network / Discover tab (Neon's track, F4b): its root and player profile sub-route.
List<RouteBase> buildNetworkTabRoutes({
  required PlayWithFriendAction playWithFriend,
}) => [
  GoRoute(
    path: AppRoutes.network,
    builder: (context, state) => const NetworkScreen(),
    routes: [
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: 'player/:userId',
        builder: (context, state) => FriendProfileScreen(
          userId: state.pathParameters['userId']!,
          onPlayWith: (friend) => playWithFriend(context, friend),
        ),
      ),
    ],
  ),
];
