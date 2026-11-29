import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_choice_tile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "General" and every topic as a tile, three to a row, with how many rounds each holds.
class RoomTopicGrid extends StatelessWidget {
  const RoomTopicGrid({
    required this.topics,
    required this.pickedSlugs,
    required this.onPickGeneral,
    required this.onToggle,
    super.key,
  });

  final List<BattleTopic> topics;
  final List<String> pickedSlugs;
  final VoidCallback onPickGeneral;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: MatchSpacing.small,
      crossAxisSpacing: MatchSpacing.small,
      childAspectRatio: 1.9,
      children: [
        RoomChoiceTile(
          label: l10n.roomTopicsGeneral,
          isSelected: pickedSlugs.isEmpty,
          onTap: onPickGeneral,
        ),
        for (final topic in topics)
          RoomChoiceTile(
            label: topic.name,
            tag: '${topic.countRoundsAtLevel(RoomDifficultyLevel.mixed)}',
            isSelected: pickedSlugs.contains(topic.slug),
            onTap: () => onToggle(topic.slug),
          ),
      ],
    );
  }
}
