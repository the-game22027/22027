import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_card.dart';

/// How close a guessed player is on one axis (`08` §22.2): the server decides, never the app.
enum RadarTileState { hit, near, miss }

/// Which way the hidden player's number lies from the guessed one.
enum RadarArrow { up, down }

class RadarTile {
  const RadarTile({
    required this.axis,
    required this.state,
    this.arrow,
    this.value,
  });

  final RadarAxis axis;
  final RadarTileState state;

  /// Only on a number tile, and only in the guesser's copy.
  final RadarArrow? arrow;

  /// The guessed player's value; only the guesser ever has it.
  final RadarValue? value;
}

/// One reading: the six tiles for one guess. Your own has the [entity] and the values; the
/// rival's has colours only (DEC-93 a).
class RadarGuess {
  const RadarGuess({
    required this.participantId,
    required this.guessNo,
    required this.tiles,
    this.entity,
  });

  final String participantId;
  final int guessNo;
  final List<RadarTile> tiles;
  final EntityRef? entity;
}
