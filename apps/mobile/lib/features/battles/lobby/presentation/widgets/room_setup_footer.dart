import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/segmented_tabs.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_draft.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_length_picker.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_setup_section.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The bottom of the room setup, always in reach, in this order: the match length (with the total
/// beside its title), the level, and the button that makes the room. No card around them: each
/// has its own label on the screen's solid floor.
class RoomSetupFooter extends StatelessWidget {
  const RoomSetupFooter({
    required this.draft,
    required this.isEditing,
    required this.isSaving,
    required this.onPickLength,
    required this.onPickLevel,
    required this.onSave,
    super.key,
  });

  final RoomDraft draft;
  final bool isEditing;
  final bool isSaving;
  final ValueChanged<RoomLength> onPickLength;
  final ValueChanged<RoomDifficultyLevel> onPickLevel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: NightMatchColors.pitchNight,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.medium,
          MatchSpacing.screenGutter,
          MatchSpacing.medium + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RoomSetupSection(
              title: l10n.roomSetupLengthTitle,
              note: l10n.roomSetupLengthTotal(
                draft.totalRounds,
                draft.estimatedMinutes,
              ),
              child: RoomLengthPicker(
                selected: draft.length,
                onSelected: onPickLength,
              ),
            ),
            const SizedBox(height: MatchSpacing.medium),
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
                onSelected: onPickLevel,
              ),
            ),
            const SizedBox(height: MatchSpacing.medium),
            AmberButton(
              label: isEditing
                  ? l10n.roomSetupSaveButton
                  : l10n.roomSetupCreateButton,
              isBusy: isSaving,
              onPressed: onSave,
            ),
          ],
        ),
      ),
    );
  }
}
