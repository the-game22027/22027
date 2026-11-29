import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/segmented_tabs.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_draft.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_length_picker.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The bottom of the room setup, always in reach: the match length, the level, the total and the
/// button that makes the room. Above it the host customizes the games and topics.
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
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(MatchRadius.sheet),
        ),
        border: Border(top: BorderSide(color: NightMatchColors.line)),
      ),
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
            RoomLengthPicker(selected: draft.length, onSelected: onPickLength),
            const SizedBox(height: MatchSpacing.small),
            SegmentedTabs<RoomDifficultyLevel>(
              options: [
                (RoomDifficultyLevel.mixed, l10n.roomLevelMixed),
                (RoomDifficultyLevel.easy, l10n.roomLevelEasy),
                (RoomDifficultyLevel.medium, l10n.roomLevelMedium),
                (RoomDifficultyLevel.hard, l10n.roomLevelHard),
              ],
              selected: draft.level,
              onSelected: onPickLevel,
            ),
            const SizedBox(height: MatchSpacing.small),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.roomSetupTotalTitle, style: context.matchText.label),
                Text(
                  l10n.roomSetupTotalValue(
                    draft.totalRounds,
                    draft.estimatedMinutes,
                  ),
                  style: context.matchText.label.copyWith(
                    color: NightMatchColors.amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: MatchSpacing.small),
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
