import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/components/segmented_tabs.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/games/shared/domain/models/game_catalog.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_limits.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/room_setup_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_length_picker.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_segment_list.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_setup_section.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The host chooses the length, the games, the topics and the level (artboard `RoomSetup`).
/// Before the room exists the save creates it; in the lobby it updates the room.
class RoomSetupScreen extends ConsumerWidget {
  const RoomSetupScreen({required this.isEditing, super.key});

  final bool isEditing;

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
    return Scaffold(
      body: Column(
        children: [
          ScreenHeader(title: l10n.roomLobbyTitle),
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                MatchSpacing.screenGutter,
                MatchSpacing.small,
                MatchSpacing.screenGutter,
                MatchSpacing.huge,
              ),
              children: [
                RoomSetupSection(
                  title: l10n.roomSetupLengthTitle,
                  child: RoomLengthPicker(
                    selected: draft.length,
                    onSelected: viewModel.pickLength,
                  ),
                ),
                const SizedBox(height: 22),
                RoomSetupSection(
                  title: l10n.roomSetupGamesTitle,
                  note: l10n.roomSetupGamesCount(
                    draft.segments.length,
                    maxRoomSegments,
                  ),
                  child: Column(
                    children: [
                      RoomSegmentList(
                        segments: draft.segments,
                        onChangeRounds: viewModel.changeRounds,
                        onRemove: viewModel.removeGame,
                      ),
                      _TotalCard(
                        rounds: draft.totalRounds,
                        minutes: draft.estimatedMinutes,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                RoomSetupSection(
                  title: draft.isFull
                      ? l10n.roomSetupAddFull(maxRoomSegments)
                      : l10n.roomSetupAddTitle,
                  child: Wrap(
                    spacing: MatchSpacing.small,
                    runSpacing: MatchSpacing.small,
                    children: [
                      for (final gameType in playableGameTypes)
                        RoomChoiceChip(
                          label: '+ ${describeGameGuide(gameType, l10n).name}',
                          tag: findGameSeats(gameType) == GameSeats.fourOrMore
                              ? '4+'
                              : null,
                          isEnabled: !draft.isFull,
                          onTap: () => viewModel.addGame(gameType),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                RoomSetupSection(
                  title: l10n.roomSetupTopicsTitle,
                  note: l10n.roomSetupTopicsLimit(maxRoomTopics),
                  child: Wrap(
                    spacing: MatchSpacing.small,
                    runSpacing: MatchSpacing.small,
                    children: [
                      RoomChoiceChip(
                        label: l10n.roomTopicsGeneral,
                        isSelected: draft.topics.isEmpty,
                        onTap: viewModel.pickGeneralTopic,
                      ),
                      for (final topic in setup.topics)
                        RoomChoiceChip(
                          label: topic.name,
                          isSelected: draft.topics.contains(topic.slug),
                          onTap: () => viewModel.toggleTopic(topic.slug),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                RoomSetupSection(
                  title: l10n.roomSetupLevelTitle,
                  child: SegmentedTabs<RoomDifficultyLevel>(
                    options: [
                      (RoomDifficultyLevel.mixed, l10n.roomLevelMixed),
                      (RoomDifficultyLevel.easy, l10n.roomLevelEasy),
                      (RoomDifficultyLevel.medium, l10n.roomLevelMedium),
                      (RoomDifficultyLevel.hard, l10n.roomLevelHard),
                    ],
                    selected: draft.level,
                    onSelected: viewModel.pickLevel,
                  ),
                ),
                const SizedBox(height: 22),
                AmberButton(
                  label: isEditing
                      ? l10n.roomSetupSaveButton
                      : l10n.roomSetupCreateButton,
                  isBusy: setup.isSaving,
                  onPressed: viewModel.save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _errorText(AppLocalizations l10n, String code) => switch (code) {
    'INVALID_SEGMENTS' || 'INVALID_TOPICS' => l10n.roomErrorInvalidSegments,
    'PLAYER_BUSY' => l10n.errorConflict,
    _ => l10n.errorUnexpected,
  };
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.rounds, required this.minutes});

  final int rounds;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.raised,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l10n.roomSetupTotalTitle, style: context.matchText.label),
          Text(
            l10n.roomSetupTotalValue(rounds, minutes),
            style: context.matchText.label.copyWith(
              color: NightMatchColors.amber,
            ),
          ),
        ],
      ),
    );
  }
}
