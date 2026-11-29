import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_choice_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "General" and every topic in one row that scrolls sideways, with the rounds each holds and a
/// button that picks it.
class RoomTopicRow extends StatelessWidget {
  const RoomTopicRow({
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
    return RoomChoiceRow(
      cards: [
        RoomChoiceCard(
          actionKey: const Key('topic-general'),
          buildMark: (color) =>
              AppIcon(AppIcons.stadium, color: color, size: 19),
          label: l10n.roomTopicsGeneral,
          actionLabel: l10n.roomPickTopicLabel(l10n.roomTopicsGeneral),
          isPicked: pickedSlugs.isEmpty,
          onPressed: onPickGeneral,
        ),
        for (final topic in topics)
          RoomChoiceCard(
            actionKey: Key('topic-${topic.slug}'),
            buildMark: (color) =>
                AppIcon(AppIcons.ball, color: color, size: 19),
            label: topic.name,
            actionLabel: l10n.roomPickTopicLabel(topic.name),
            tag: '${topic.countRoundsAtLevel(RoomDifficultyLevel.mixed)}',
            isPicked: pickedSlugs.contains(topic.slug),
            onPressed: () => onToggle(topic.slug),
          ),
      ],
    );
  }
}
