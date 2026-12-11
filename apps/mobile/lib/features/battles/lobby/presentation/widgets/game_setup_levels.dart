import 'package:flutter/material.dart';

import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/game_setup_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/match_level_tiles.dart';

/// The four levels as tiles; a level that cannot fill the rounds is greyed
/// (artboard `GameSetup`).
class GameSetupLevelTiles extends StatelessWidget {
  const GameSetupLevelTiles({
    required this.setup,
    required this.onPick,
    super.key,
  });

  final GameSetupState setup;
  final ValueChanged<RoomDifficultyLevel> onPick;

  @override
  Widget build(BuildContext context) => MatchLevelTiles(
    selected: setup.level,
    onPick: onPick,
    isLevelEnabled: setup.canFillRoundsAtLevel,
  );
}
