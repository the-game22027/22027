import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_join_refusal.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/play_with_friend_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// What the squad tab's "العب معاه" runs: the app router hands it to the social feature, so
/// social never imports battles. Opens the lobby with the friend invited, or says why not.
Future<void> playWithFriend(BuildContext context, PublicUser friend) async {
  final container = ProviderScope.containerOf(context);
  final router = GoRouter.of(context);
  final overlay = Overlay.of(context, rootOverlay: true);
  final l10n = AppLocalizations.of(context);
  final refusal = await container
      .read(playWithFriendViewModelProvider.notifier)
      .startRoomWithFriend(friend.id);
  switch (refusal) {
    case null:
      await router.push(PlayPaths.lobby);
    case 'PLAYER_BUSY':
      await router.push(PlayPaths.linkFailed(RoomJoinRefusal.busy));
    case _:
      TopNotice.showOn(overlay, l10n.errorUnexpected);
  }
}
