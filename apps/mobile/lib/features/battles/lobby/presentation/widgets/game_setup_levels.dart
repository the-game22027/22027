import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/game_setup_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The four levels as tiles with bars, no counts; a level that cannot fill the rounds is
/// greyed (artboard `GameSetup`).
class GameSetupLevelTiles extends StatelessWidget {
  const GameSetupLevelTiles({
    required this.setup,
    required this.onPick,
    super.key,
  });

  final GameSetupState setup;
  final ValueChanged<RoomDifficultyLevel> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final names = {
      RoomDifficultyLevel.mixed: l10n.roomLevelMixed,
      RoomDifficultyLevel.easy: l10n.roomLevelEasy,
      RoomDifficultyLevel.medium: l10n.roomLevelMedium,
      RoomDifficultyLevel.hard: l10n.roomLevelHard,
    };
    return Row(
      children: [
        for (final level in RoomDifficultyLevel.values) ...[
          if (level != RoomDifficultyLevel.mixed)
            const SizedBox(width: MatchSpacing.small - 2),
          Expanded(
            child: _LevelTile(
              name: names[level]!,
              bars: level.index,
              isPicked: setup.level == level,
              isEnabled: setup.canFillRoundsAtLevel(level),
              onTap: () => onPick(level),
            ),
          ),
        ],
      ],
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.name,
    required this.bars,
    required this.isPicked,
    required this.isEnabled,
    required this.onTap,
  });

  final String name;
  final int bars;
  final bool isPicked;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isPicked ? NightMatchColors.accent : NightMatchColors.ink;
    return Semantics(
      button: true,
      selected: isPicked,
      enabled: isEnabled,
      child: Opacity(
        opacity: isEnabled ? 1 : 0.4,
        child: GlassEdge(
          borderRadius: BorderRadius.circular(MatchRadius.medium),
          color: isPicked
              ? Color.alphaBlend(
                  NightMatchColors.accent.withValues(alpha: 0.14),
                  NightMatchColors.raised,
                )
              : NightMatchColors.raised,
          edgeColor: isPicked ? NightMatchColors.accent : NightMatchColors.ink,
          child: PressableSurface(
            onTap: isEnabled ? onTap : null,
            borderRadius: BorderRadius.circular(MatchRadius.medium),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 62),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var bar = 1; bar <= 3; bar++)
                        Container(
                          width: 4,
                          height: bar <= bars ? 6.0 + bar * 3 : 4,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    name,
                    style: context.matchText.label.copyWith(
                      fontSize: 12,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
