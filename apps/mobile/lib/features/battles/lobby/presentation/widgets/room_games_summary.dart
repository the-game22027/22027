import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/shared/presentation/widgets/game_guide.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The games the room will play, how many rounds, the topics and the level (artboard
/// `RoomLobby`); the host gets an edit button.
class RoomGamesSummary extends StatelessWidget {
  const RoomGamesSummary({required this.room, this.onEdit, super.key});

  final BattleRoom room;

  /// Null for a member: only the host changes the games.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final segments = room.segments;
    final games = segments.isEmpty
        ? describeGameGuide(room.gameType, l10n).name
        : segments
              .map(
                (segment) =>
                    '${describeGameGuide(segment.gameType, l10n).name} ${segment.roundCount}',
              )
              .join(' · ');
    final totalRounds = segments.fold<int>(
      0,
      (sum, segment) => sum + segment.roundCount,
    );
    final details = [
      if (totalRounds > 0) l10n.roomRoundsCount(totalRounds),
      room.topics.isEmpty ? l10n.roomTopicsGeneral : room.topics.join('، '),
      _levelName(l10n, room.difficultyLevel),
    ].join(' · ');
    return SolidCard(
      radius: MatchRadius.medium,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: MatchSpacing.medium,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(games, style: context.matchText.label),
                const SizedBox(height: 2),
                Text(
                  details,
                  style: context.matchText.caption.copyWith(
                    color: NightMatchColors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (onEdit != null)
            TextButton(onPressed: onEdit, child: Text(l10n.roomEditButton)),
        ],
      ),
    );
  }
}

String _levelName(AppLocalizations l10n, RoomDifficultyLevel level) =>
    switch (level) {
      RoomDifficultyLevel.mixed => l10n.roomLevelMixed,
      RoomDifficultyLevel.easy => l10n.roomLevelEasy,
      RoomDifficultyLevel.medium => l10n.roomLevelMedium,
      RoomDifficultyLevel.hard => l10n.roomLevelHard,
    };
