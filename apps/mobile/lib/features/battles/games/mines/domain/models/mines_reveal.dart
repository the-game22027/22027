import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';

/// Why a `MINES` round ended (`08` §10 item 6).
enum MinesRoundEndReason {
  lastHeart,
  noSafeAnswers,
  maxTurns,
  forfeit,
  unknown,
}

/// What `round:result.reveal` shows for `MINES` (`WEBSOCKET.md` §4.4): every player's mines,
/// now public, and a few safe answers nobody said.
class MinesReveal {
  const MinesReveal({
    required this.reason,
    required this.minesByParticipant,
    required this.unsaidAnswers,
  });

  final MinesRoundEndReason reason;
  final Map<String, List<MineRef>> minesByParticipant;
  final List<EntityRef> unsaidAnswers;
}

/// Reads a `MINES` reveal; a missing list is shown as empty.
MinesReveal readMinesReveal(Map<String, Object?> json) {
  final reveal = JsonObjectReader(json, 'round:result.reveal');
  return MinesReveal(
    reason: switch (reveal.readOptionalString('reason')) {
      'LAST_HEART' => MinesRoundEndReason.lastHeart,
      'NO_SAFE_ANSWERS' => MinesRoundEndReason.noSafeAnswers,
      'MAX_TURNS' => MinesRoundEndReason.maxTurns,
      'FORFEIT' => MinesRoundEndReason.forfeit,
      _ => MinesRoundEndReason.unknown,
    },
    minesByParticipant: {
      if (reveal.json.containsKey('mines'))
        for (final group in reveal.readObjectList('mines'))
          group.readString('participantId'): readMines(
            group.readObjectList('mines'),
          ),
    },
    unsaidAnswers: [
      if (reveal.json.containsKey('sampleAnswers'))
        for (final answer in reveal.readObjectList('sampleAnswers'))
          readEntityRef(answer),
    ],
  );
}
