import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/lobby_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/close_room_sheet.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/lobby_body.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The room before the match (artboards `RoomLobby` for the host, `RoomLobbyMember` for the
/// others): the code, the games, who is in, and the start button for the host. Going back leaves
/// the room: a member just leaves, the host is asked and then closes it for everyone.
class RoomLobbyScreen extends ConsumerWidget {
  const RoomLobbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lobby = ref.watch(lobbyViewModelProvider);
    ref
      ..listen(lobbyViewModelProvider.select((state) => state.room), (_, room) {
        if (room == null) _leaveLobby(context, ref);
      })
      ..listen(lobbyViewModelProvider.select((state) => state.errorCode), (
        _,
        code,
      ) {
        if (code == null) return;
        TopNotice.show(context, _errorText(l10n, code));
      })
      ..listen(
        battleSessionProvider.select((session) => session.battle?.battleId),
        (_, battleId) {
          if (battleId != null) context.go(PlayPaths.battle);
        },
      );
    final room = lobby.room;
    // The system back does what the header's back does: nobody stays in a room they left.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_goBack(context, ref));
      },
      child: Scaffold(
        body: PitchWorld(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenHeader(
                title: l10n.roomLobbyTitle,
                onBack: () => _goBack(context, ref),
                action: lobby.isHost
                    ? TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: NightMatchColors.wrong,
                        ),
                        onPressed: () => unawaited(_goBack(context, ref)),
                        child: Text(l10n.roomCloseButton),
                      )
                    : null,
              ),
              if (room != null)
                Expanded(
                  child: LobbyBody(room: room, lobby: lobby, l10n: l10n),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// A member leaves the room; the host is asked, then closes it for everyone. Either way the
  /// room listener above takes the player back to the arena once the room is gone.
  Future<void> _goBack(BuildContext context, WidgetRef ref) async {
    final lobby = ref.read(lobbyViewModelProvider);
    final viewModel = ref.read(lobbyViewModelProvider.notifier);
    if (lobby.room == null) return context.go(AppRoutes.play);
    if (!lobby.isHost) return viewModel.leaveRoom();
    if (await askHostToCloseRoom(context)) await viewModel.closeRoom();
  }

  void _leaveLobby(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final reason = ref.read(lobbyViewModelProvider).endReason;
    final (message, detail) = switch (reason) {
      'REMOVED' => (l10n.roomEndedRemoved, null),
      // The host left, and with them the room: not a removal, so its own title.
      'HOST_CLOSED' => (l10n.roomEndedClosed, l10n.roomEndedClosedDetail),
      _ => (null, null),
    };
    context.go(AppRoutes.play);
    if (message != null) {
      TopNotice.show(context, message, detail: detail);
    }
  }

  String _errorText(AppLocalizations l10n, String code) => switch (code) {
    'ROOM_NOT_ENOUGH_PLAYERS' => l10n.roomErrorNotEnoughPlayers,
    'NOT_ENOUGH_CONTENT' => l10n.roomErrorNotEnoughContent,
    _ => l10n.errorUnexpected,
  };
}
