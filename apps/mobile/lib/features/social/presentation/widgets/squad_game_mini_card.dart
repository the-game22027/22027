import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_box.dart';
import 'package:the_game/core/design/games/game_stage.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/models/game_type.dart';

/// Compact 2+ group game tile ("وتنفع للمّة كمان": VAULT, THREAD on `SquadNext.dc.html`).
class SquadGameMiniCard extends StatelessWidget {
  const SquadGameMiniCard({
    required this.cardKey,
    required this.gameType,
    required this.name,
    required this.onTap,
    super.key,
  });

  final Key cardKey;
  final GameType gameType;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressableBox(
    key: cardKey,
    onTap: onTap,
    padding: const EdgeInsets.only(bottom: MatchSpacing.small),
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(MatchRadius.medium + 2),
      border: Border.all(color: NightMatchColors.faintLine),
    ),
    child: Column(
      children: [
        SizedBox(
          height: 96,
          child: GameStage(gameType: gameType, name: name),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '2+',
            style: context.matchText.digits.copyWith(fontSize: 12),
          ),
        ),
      ],
    ),
  );
}
