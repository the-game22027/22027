import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/lobby_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The bottom of the lobby for the host: start the match.
class HostFooter extends ConsumerWidget {
  const HostFooter({required this.lobby, required this.l10n, super.key});

  final LobbyState lobby;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AmberButton(
        label: l10n.roomStartButton,
        isBusy: lobby.isBusy,
        onPressed: ref.read(lobbyViewModelProvider.notifier).startBattle,
      ),
      const SizedBox(height: 10),
      Text(
        l10n.roomNoPointsNote,
        textAlign: TextAlign.center,
        style: context.matchText.caption.copyWith(
          color: NightMatchColors.muted,
        ),
      ),
    ],
  );
}

/// The bottom of the lobby for a member: wait for the host, or leave.
class MemberFooter extends ConsumerWidget {
  const MemberFooter({
    required this.room,
    required this.lobby,
    required this.l10n,
    super.key,
  });

  final BattleRoom room;
  final LobbyState lobby;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsetsDirectional.all(14),
          decoration: BoxDecoration(
            color: NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.medium),
          ),
          child: Text(
            l10n.roomWaitingForHost(room.host.displayName),
            textAlign: TextAlign.center,
            style: context.matchText.label,
          ),
        ),
      ),
      const SizedBox(height: 10),
      DangerButton(
        label: l10n.roomLeaveButton,
        isBusy: lobby.isBusy,
        onPressed: ref.read(lobbyViewModelProvider.notifier).leaveRoom,
      ),
    ],
  );
}
