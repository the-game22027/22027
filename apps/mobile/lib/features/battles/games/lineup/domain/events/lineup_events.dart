import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/engine/domain/events/game_round_event.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_point_values.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_teams.dart';
import 'package:the_game/features/battles/games/lineup/domain/reducers/lineup_reducer.dart';

/// Every `LINEUP` event; each applies itself through [applyLineupEvent].
sealed class LineupEvent extends GameRoundEvent {
  const LineupEvent({required super.serverTime, super.battleId, super.seq});

  @override
  CurrentRound? applyTo(CurrentRound? round, RoundContext context) =>
      applyLineupEvent(round, this, context);
}

/// `round:start` of a `LINEUP` round: one team's XI in a famous match (`08` §14.1).
class LineupRoundStarted extends LineupEvent implements GameRoundStarted {
  const LineupRoundStarted({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.title,
    required this.slots,
    required this.shown,
    required this.pointValues,
    required this.roundDeadlineAt,
    this.hintsAt,
    this.teams,
  });

  final int roundNo;

  /// The match and the team, in the viewer's language.
  final String title;

  /// Both teams with their logos and the match line; null from an older bundle.
  final LineupTeams? teams;
  final List<LineupSlotSpec> slots;

  /// Three names beside the pitch; one of them was on the bench (the fake).
  final List<EntityRef> shown;

  /// What each move is worth this round.
  final LineupPointValues pointValues;
  final DateTime roundDeadlineAt;

  /// When the first letters come out; null when the round has no hints.
  final DateTime? hintsAt;
}

/// `lineup:placed`: a name went on the board. [participantId] is null for the real shown names
/// placed after the fake was unmasked.
class LineupNamePlaced extends LineupEvent {
  const LineupNamePlaced({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.slot,
    required this.player,
    required this.points,
    this.participantId,
  });

  final int roundNo;
  final int slot;
  final EntityRef player;

  /// This round's points per participant after the move, as the server counted them.
  final Map<String, int> points;
  final String? participantId;
}

/// `lineup:wrong`: a name that is not in the XI; that player is locked out for a moment.
class LineupWrongName extends LineupEvent {
  const LineupWrongName({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    this.player,
  });

  final int roundNo;
  final String participantId;

  /// The player the name matched, only when `showWrongAnswers` is on; never the typed text.
  final EntityRef? player;
}

/// `lineup:accused`: someone typed a shown name. [player] (the fake) only when the accusation was right.
class LineupAccused extends LineupEvent {
  const LineupAccused({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.isRight,
    required this.points,
    this.player,
  });

  final int roundNo;
  final String participantId;
  final bool isRight;
  final EntityRef? player;

  /// This round's points per participant after the move, as the server counted them.
  final Map<String, int> points;
}

/// `lineup:hint`: the first letter of each empty slot's player, in the viewer's language.
class LineupHintsGiven extends LineupEvent {
  const LineupHintsGiven({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.letters,
  });

  final int roundNo;

  /// Slot → letter.
  final Map<int, String> letters;
}
