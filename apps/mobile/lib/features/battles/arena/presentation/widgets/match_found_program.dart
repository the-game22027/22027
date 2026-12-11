import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';

/// One game in the match programme: a segment, or the single game an older server sent.
class MatchProgramLine {
  const MatchProgramLine({required this.gameType, this.roundCount});

  final GameType gameType;
  final int? roundCount;
}

/// The games in order. With no segments, one line from the battle's game and `roundCount`.
List<MatchProgramLine> findMatchProgramLines(BattleState battle) {
  if (battle.segments.isNotEmpty) {
    return [
      for (final segment in battle.segments)
        MatchProgramLine(
          gameType: segment.gameType,
          roundCount: segment.roundCount,
        ),
    ];
  }
  return [
    MatchProgramLine(
      gameType: battle.gameType,
      roundCount: readRoundCountFromPublicConfig(battle.publicConfig),
    ),
  ];
}

/// `config.roundCount` when the server sent a number; otherwise nothing to show.
int? readRoundCountFromPublicConfig(Map<String, Object?> publicConfig) {
  final raw = publicConfig['roundCount'];
  return raw is num ? raw.toInt() : null;
}

/// Every round in the programme, skipping a line whose count the server omitted.
int sumRoundsInMatchProgram(Iterable<MatchProgramLine> lines) =>
    lines.fold(0, (total, line) => total + (line.roundCount ?? 0));
