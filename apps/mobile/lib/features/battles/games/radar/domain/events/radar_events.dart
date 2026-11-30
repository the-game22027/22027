import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_card.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_tile.dart';
import 'package:the_game/features/battles/games/radar/domain/reducers/radar_reducer.dart';

/// Every `RADAR` event; each applies itself through [applyRadarEvent].
sealed class RadarEvent extends GameRoundEvent {
  const RadarEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyRadarEvent(round, this, context);
}

/// `round:start` (`08` §22.1): your own deal, the axes, the guesses and scouts you have, and when
/// the server hides for whoever has not. Nobody moves first (`firstMover: NONE`).
class RadarRoundStarted extends RadarEvent implements GameRoundStarted {
  const RadarRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.cards,
    required this.axes,
    required this.maxGuesses,
    required this.scoutsLeft,
    required this.hideDeadlineAt,
  });

  final int roundNo;
  final List<RadarCard> cards;
  final List<RadarAxis> axes;
  final int maxGuesses;
  final int scoutsLeft;
  final DateTime hideDeadlineAt;
}

/// `radar:hidden`: [participantId] has hidden a card; [isAuto] when the server did it at the
/// deadline.
class RadarPlayerHid extends RadarEvent {
  const RadarPlayerHid({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.isAuto,
  });

  final int roundNo;
  final String participantId;
  final bool isAuto;
}

/// `radar:hunt`: both hid; the hunt runs until [huntDeadlineAt]. [hidden] is, in your copy, the
/// card you hid.
class RadarHuntStarted extends RadarEvent {
  const RadarHuntStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.huntDeadlineAt,
    required this.maxGuesses,
    this.hidden,
  });

  final int roundNo;
  final DateTime huntDeadlineAt;
  final int maxGuesses;
  final RadarCard? hidden;
}

/// `radar:read`: one reading by [guess]'s player. A found guess sends none (`round:result`
/// follows).
class RadarReadingReceived extends RadarEvent {
  const RadarReadingReceived({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.guess,
  });

  final int roundNo;
  final RadarGuess guess;
}
