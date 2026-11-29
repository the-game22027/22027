import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/game_setup_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A bold section title of the game setup.
class GameSetupTitle extends StatelessWidget {
  const GameSetupTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: context.matchText.label.copyWith(fontSize: 15));
}

/// The topics as chips with their round counts; "everything" first (artboard `GameSetup`).
class GameSetupTopicChips extends StatelessWidget {
  const GameSetupTopicChips({
    required this.setup,
    required this.onPickEvery,
    required this.onToggle,
    super.key,
  });

  final GameSetupState setup;
  final VoidCallback onPickEvery;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: MatchSpacing.small,
      runSpacing: MatchSpacing.small,
      children: [
        _TopicChip(
          label: l10n.gameSetupAllTopics,
          count: setup.countRoundsAtLevel(RoomDifficultyLevel.mixed),
          isPicked: setup.pickedTopicSlugs.isEmpty,
          onTap: onPickEvery,
        ),
        for (final topic in setup.topics)
          _TopicChip(
            label: topic.name,
            count: topic.countRoundsAtLevel(RoomDifficultyLevel.mixed),
            isPicked: setup.pickedTopicSlugs.contains(topic.slug),
            onTap: () => onToggle(topic.slug),
          ),
      ],
    );
  }
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({
    required this.label,
    required this.count,
    required this.isPicked,
    required this.onTap,
  });

  final String label;
  final int? count;
  final bool isPicked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: isPicked,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isPicked
              ? NightMatchColors.amber.withValues(alpha: 0.14)
              : NightMatchColors.raised,
          borderRadius: BorderRadius.circular(MatchRadius.pill),
          border: Border.all(
            color: isPicked ? NightMatchColors.amber : NightMatchColors.line,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: context.matchText.label.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isPicked ? NightMatchColors.amber : NightMatchColors.ink,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Text(
                '$count',
                style: context.matchText.digits.copyWith(
                  fontSize: 12,
                  color:
                      (isPicked ? NightMatchColors.amber : NightMatchColors.ink)
                          .withValues(alpha: 0.75),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
