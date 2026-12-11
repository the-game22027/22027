import 'package:flutter/material.dart';

import 'package:the_game/core/design/leagues/league_logo.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/room_choice_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "General" and every topic in one row that scrolls sideways, each with a button that picks it.
/// No counts: the player never sees how many questions a topic holds (PO, 2026-11-30).
class RoomTopicRow extends StatelessWidget {
  const RoomTopicRow({
    required this.topics,
    required this.pickedSlugs,
    required this.onPickGeneral,
    required this.onToggle,
    super.key,
  });

  /// About 70 % of the card's round mark, so the logo breathes inside the light disc.
  static const _logoSize = 25.0;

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
          markOnLightDisc: true,
          buildMark: (_) => const LeagueLogo(slug: 'general', size: _logoSize),
          label: l10n.roomTopicsGeneral,
          actionLabel: l10n.roomPickTopicLabel(l10n.roomTopicsGeneral),
          isPicked: pickedSlugs.isEmpty,
          onPressed: onPickGeneral,
        ),
        for (final topic in topics)
          RoomChoiceCard(
            actionKey: Key('topic-${topic.slug}'),
            markOnLightDisc: true,
            buildMark: (_) => LeagueLogo(slug: topic.slug, size: _logoSize),
            label: topic.name,
            actionLabel: l10n.roomPickTopicLabel(topic.name),
            isPicked: pickedSlugs.contains(topic.slug),
            onPressed: () => onToggle(topic.slug),
          ),
      ],
    );
  }
}
