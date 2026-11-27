import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_invite.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_join_refusal.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/room_invites_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_invite_banner.dart';

/// Shows the newest waiting invite over [child] (the app shell). Join opens the lobby; a swipe
/// declines it silently (the friend is not told). Expired invites hide by the server clock.
class RoomInviteBannerHost extends ConsumerStatefulWidget {
  const RoomInviteBannerHost({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<RoomInviteBannerHost> createState() =>
      _RoomInviteBannerHostState();
}

class _RoomInviteBannerHostState extends ConsumerState<RoomInviteBannerHost> {
  String? _joiningInviteId;

  Future<void> _join(RoomInvite invite) async {
    setState(() => _joiningInviteId = invite.inviteId);
    final router = GoRouter.of(context);
    try {
      await ref
          .read(roomInvitesViewModelProvider.notifier)
          .acceptInvite(invite);
      unawaited(router.push(PlayPaths.lobby));
    } on AppError catch (error) {
      final code = error is ApiProblemError ? error.problem.code : null;
      unawaited(
        router.push(
          PlayPaths.linkFailed(
            findRoomJoinRefusalByCode(code) ?? RoomJoinRefusal.notFound,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _joiningInviteId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final invites = ref.watch(roomInvitesViewModelProvider).value ?? const [];
    return Stack(
      children: [
        widget.child,
        // Only while an invite waits, so an idle app has no ticking timer.
        if (invites.isNotEmpty)
          ServerClockTicker(
            interval: const Duration(seconds: 1),
            builder: (context, serverNow) {
              final invite = invites
                  .where((invite) => !invite.hasExpiredAt(serverNow))
                  .firstOrNull;
              if (invite == null) return const SizedBox.shrink();
              return PositionedDirectional(
                top: 0,
                start: 24,
                end: 24,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(top: 8),
                    child: Dismissible(
                      key: ValueKey(invite.inviteId),
                      onDismissed: (_) => ref
                          .read(roomInvitesViewModelProvider.notifier)
                          .declineInvite(invite),
                      child: RoomInviteBanner(
                        invite: invite,
                        isJoining: _joiningInviteId == invite.inviteId,
                        onJoin: () => _join(invite),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
