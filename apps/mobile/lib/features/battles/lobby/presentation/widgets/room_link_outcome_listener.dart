import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_join_refusal.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/room_link_view_model.dart';

/// Opens the lobby, or the screen that says why not, once a room link the player opened has been
/// joined (`03` §3.6). It sits over the app shell, so a link works after sign-in too.
class RoomLinkOutcomeListener extends ConsumerWidget {
  const RoomLinkOutcomeListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(roomLinkViewModelProvider, (_, link) {
      if (link == null) return;
      final notifier = ref.read(roomLinkViewModelProvider.notifier);
      switch (link.status) {
        case RoomLinkStatus.joined:
          notifier.forgetRoomLink();
          context.push(PlayPaths.lobby);
        case RoomLinkStatus.failed:
          notifier.forgetRoomLink();
          context.push(
            PlayPaths.linkFailed(
              findRoomJoinRefusalByCode(link.errorCode) ??
                  RoomJoinRefusal.notFound,
            ),
          );
        case RoomLinkStatus.waitingForSignIn || RoomLinkStatus.joining:
          break;
      }
    });
    return child;
  }
}
