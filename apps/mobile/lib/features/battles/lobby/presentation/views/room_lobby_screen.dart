import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/lobby_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/lobby_body.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The room before the match (artboards `RoomLobby` for the host, `RoomLobbyMember` for the
/// others): the code, the games, who is in, and the start button for the host.
class RoomLobbyScreen extends ConsumerWidget {
  const RoomLobbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lobby = ref.watch(lobbyViewModelProvider);
    final viewModel = ref.read(lobbyViewModelProvider.notifier);
    ref
      ..listen(lobbyViewModelProvider.select((state) => state.room), (_, room) {
        if (room == null) _leaveLobby(context, ref);
      })
      ..listen(lobbyViewModelProvider.select((state) => state.errorCode), (
        _,
        code,
      ) {
        if (code == null) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_errorText(l10n, code))));
      })
      ..listen(
        battleSessionProvider.select((session) => session.battle?.battleId),
        (_, battleId) {
          if (battleId != null) context.go(PlayPaths.battle);
        },
      );
    final room = lobby.room;
    return Scaffold(
      body: PitchWorld(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(
              title: l10n.roomLobbyTitle,
              onBack: () => context.go(AppRoutes.play),
              action: lobby.isHost
                  ? TextButton(
                      onPressed: viewModel.closeRoom,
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
    );
  }

  void _leaveLobby(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final reason = ref.read(lobbyViewModelProvider).endReason;
    final message = switch (reason) {
      'REMOVED' => l10n.roomEndedRemoved,
      'HOST_CLOSED' => l10n.roomEndedClosed,
      _ => null,
    };
    context.go(AppRoutes.play);
    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String _errorText(AppLocalizations l10n, String code) => switch (code) {
    'ROOM_NOT_ENOUGH_PLAYERS' => l10n.roomErrorNotEnoughPlayers,
    'NOT_ENOUGH_CONTENT' => l10n.roomErrorNotEnoughContent,
    _ => l10n.errorUnexpected,
  };
}
