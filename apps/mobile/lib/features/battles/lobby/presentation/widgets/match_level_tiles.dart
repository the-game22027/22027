import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/match_level_tile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The four match levels in one row. Game setup and room setup both use this picker.
class MatchLevelTiles extends StatelessWidget {
  const MatchLevelTiles({
    required this.selected,
    required this.onPick,
    this.isLevelEnabled,
    super.key,
  });

  final RoomDifficultyLevel selected;
  final ValueChanged<RoomDifficultyLevel> onPick;

  /// When this returns false the tile is greyed and does not call [onPick].
  /// Omitted means every level can be picked.
  final bool Function(RoomDifficultyLevel level)? isLevelEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final level in RoomDifficultyLevel.values) ...[
            if (level != RoomDifficultyLevel.values.first)
              const SizedBox(width: MatchSpacing.small),
            Expanded(
              child: MatchLevelTile(
                key: ValueKey(level),
                icon: iconForRoomDifficultyLevel(level),
                name: nameForRoomDifficultyLevel(l10n, level),
                caption: captionForRoomDifficultyLevel(l10n, level),
                isPicked: selected == level,
                isEnabled: isLevelEnabled?.call(level) ?? true,
                onTap: () => onPick(level),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

AppIcons iconForRoomDifficultyLevel(RoomDifficultyLevel level) =>
    switch (level) {
      RoomDifficultyLevel.mixed => AppIcons.levelMixed,
      RoomDifficultyLevel.easy => AppIcons.levelEasy,
      RoomDifficultyLevel.medium => AppIcons.levelMedium,
      RoomDifficultyLevel.hard => AppIcons.levelHard,
    };

String nameForRoomDifficultyLevel(
  AppLocalizations l10n,
  RoomDifficultyLevel level,
) => switch (level) {
  RoomDifficultyLevel.mixed => l10n.roomLevelMixed,
  RoomDifficultyLevel.easy => l10n.roomLevelEasy,
  RoomDifficultyLevel.medium => l10n.roomLevelMedium,
  RoomDifficultyLevel.hard => l10n.roomLevelHard,
};

String captionForRoomDifficultyLevel(
  AppLocalizations l10n,
  RoomDifficultyLevel level,
) => switch (level) {
  RoomDifficultyLevel.mixed => l10n.roomLevelMixedHint,
  RoomDifficultyLevel.easy => l10n.roomLevelEasyHint,
  RoomDifficultyLevel.medium => l10n.roomLevelMediumHint,
  RoomDifficultyLevel.hard => l10n.roomLevelHardHint,
};
