import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/lobby_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/lobby_footers.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_code_card.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_games_summary.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_invite_sheet.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_member_tile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The lobby's content: the code, the games, the players and the footer for the viewer's role.
class LobbyBody extends ConsumerWidget {
  const LobbyBody({
    required this.room,
    required this.lobby,
    required this.l10n,
    super.key,
  });

  final BattleRoom room;
  final LobbyState lobby;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(lobbyViewModelProvider.notifier);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.screenGutter,
            ),
            children: [
              RoomCodeCard(
                code: room.code,
                onShareLink: viewModel.shareRoomLink,
                onInviteFriends: () => showRoomInviteSheet(context),
              ),
              const SizedBox(height: 14),
              RoomGamesSummary(
                room: room,
                onEdit: lobby.isHost
                    ? () => context.push(PlayPaths.editRoom)
                    : null,
              ),
              const SizedBox(height: 14),
              Text(
                l10n.roomPlayersTitle(room.members.length, room.maxPlayers),
                style: context.matchText.caption.copyWith(
                  color: NightMatchColors.muted,
                ),
              ),
              const SizedBox(height: 6),
              for (final member in room.members)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 6),
                  child: RoomMemberTile(
                    name: member.user.displayName,
                    avatarUrl: member.user.avatarUrl,
                    isMe: member.user.id == lobby.myUserId,
                    isHost: room.isHostedBy(member.user.id),
                    onRemove: lobby.isHost && !room.isHostedBy(member.user.id)
                        ? () => viewModel.removeMember(member.user.id)
                        : null,
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            MatchSpacing.screenGutter,
            MatchSpacing.medium,
            MatchSpacing.screenGutter,
            MatchSpacing.huge,
          ),
          child: lobby.isHost
              ? HostFooter(lobby: lobby, l10n: l10n)
              : MemberFooter(room: room, lobby: lobby, l10n: l10n),
        ),
      ],
    );
  }
}
