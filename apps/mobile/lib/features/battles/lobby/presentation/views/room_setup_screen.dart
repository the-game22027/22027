import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/worlds/arena_world.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/lamp_bank.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_limits.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/room_setup_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_game_row.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_segment_list.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_setup_options.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_setup_section.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_topic_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The host chooses the length, the games, the topics and the level (artboard `RoomSetup`).
/// Before the room exists the save creates it; in the lobby it updates the room.
class RoomSetupScreen extends ConsumerWidget {
  const RoomSetupScreen({
    required this.isEditing,
    this.initialInviteUserIds = const [],
    super.key,
  });

  final bool isEditing;
  final List<String> initialInviteUserIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = roomSetupViewModelProvider(isEditing);
    final setup = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    ref
      ..listen(provider.select((state) => state.isSaved), (_, isSaved) {
        if (!isSaved) return;
        isEditing ? context.pop() : context.pushReplacement(PlayPaths.lobby);
      })
      ..listen(provider.select((state) => state.errorCode), (_, code) {
        if (code == null) return;
        TopNotice.show(context, _errorText(l10n, code));
      });
    final draft = setup.draft;
    return WorldScaffold(
      world: const ArenaWorld(),
      reservesFloodlightBand: false,
      body: Stack(
        children: [
          const PositionedDirectional(top: 58, start: 24, child: LampBank()),
          const PositionedDirectional(top: 58, end: 24, child: LampBank()),
          Column(
            children: [
              ScreenHeader(title: l10n.roomLobbyTitle),
              Expanded(
                child: ListView(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    MatchSpacing.screenGutter,
                    MatchSpacing.small,
                    MatchSpacing.screenGutter,
                    MatchSpacing.huge + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    RoomSetupSection(
                      title: l10n.roomSetupGamesTitle,
                      note: l10n.roomSetupGamesCount(
                        draft.segments.length,
                        maxRoomSegments,
                      ),
                      child: RoomSegmentList(
                        segments: draft.segments,
                        onChangeRounds: viewModel.changeRounds,
                        onRemove: viewModel.removeGame,
                      ),
                    ),
                    const SizedBox(height: MatchSpacing.large),
                    RoomSetupSection(
                      title: draft.isFull
                          ? l10n.roomSetupAddFull(maxRoomSegments)
                          : l10n.roomSetupAddTitle,
                      child: RoomGameRow(
                        isFull: draft.isFull,
                        onAdd: viewModel.addGame,
                      ),
                    ),
                    const SizedBox(height: MatchSpacing.large),
                    RoomSetupSection(
                      title: l10n.roomSetupTopicsTitle,
                      note: l10n.roomSetupTopicsLimit(maxRoomTopics),
                      child: RoomTopicRow(
                        topics: setup.topics,
                        pickedSlugs: draft.topics,
                        onPickGeneral: viewModel.pickGeneralTopic,
                        onToggle: viewModel.toggleTopic,
                      ),
                    ),
                    const SizedBox(height: MatchSpacing.large),
                    RoomSetupOptions(
                      draft: draft,
                      isEditing: isEditing,
                      isSaving: setup.isSaving,
                      onPickLength: viewModel.pickLength,
                      onPickLevel: viewModel.pickLevel,
                      onSave: () =>
                          viewModel.save(inviteUserIds: initialInviteUserIds),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _errorText(AppLocalizations l10n, String code) => switch (code) {
    'GAME_PLAYS_ALONE' => l10n.roomErrorGamePlaysAlone,
    'INVALID_SEGMENTS' || 'INVALID_TOPICS' => l10n.roomErrorInvalidSegments,
    'PLAYER_BUSY' => l10n.errorConflict,
    _ => l10n.errorUnexpected,
  };
}
