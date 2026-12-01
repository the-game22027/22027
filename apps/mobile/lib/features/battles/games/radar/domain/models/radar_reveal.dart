import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_tile.dart';

enum RadarOutcome { found, nobodyFound, forfeit }

/// A player hidden in the round and who hid them.
class RadarHiddenPlayer {
  const RadarHiddenPlayer({required this.hiderId, required this.entity});

  final String hiderId;
  final EntityRef entity;
}

/// The `round:result` reveal of a `RADAR` round (`WEBSOCKET.md` §4.3): both players' readings in
/// full, the two hidden players, and the best reading of each (`08` §22.1).
class RadarReveal {
  const RadarReveal({
    required this.roundNo,
    required this.outcome,
    required this.hidden,
    required this.guessesByParticipant,
    required this.bestHits,
    required this.winnerIds,
    required this.pointsByParticipant,
    this.finderId,
  });

  final int roundNo;
  final RadarOutcome outcome;
  final String? finderId;
  final List<RadarHiddenPlayer> hidden;
  final Map<String, List<RadarGuess>> guessesByParticipant;

  /// Most green tiles in one reading, per player: what decides a round nobody found.
  final Map<String, int> bestHits;
  final List<String> winnerIds;
  final Map<String, int> pointsByParticipant;

  /// The player [hiderId] hid, for the other one to hunt.
  EntityRef? hiddenBy(String hiderId) =>
      hidden.where((player) => player.hiderId == hiderId).firstOrNull?.entity;

  List<RadarGuess> guessesOf(String participantId) =>
      guessesByParticipant[participantId] ?? const [];
}
