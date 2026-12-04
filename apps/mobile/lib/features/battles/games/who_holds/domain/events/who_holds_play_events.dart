part of 'who_holds_events.dart';

class WhoHoldsTileFlipped extends WhoHoldsEvent {
  const WhoHoldsTileFlipped({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.cardNo,
    required this.tileIndex,
    required this.axis,
    required this.value,
    required this.nextFlipAt,
  });

  final int roundNo;
  final String participantId;
  final int cardNo;
  final int tileIndex;
  final WhoHoldsTileAxis axis;
  final WhoHoldsTileValue value;
  final DateTime nextFlipAt;
}

class WhoHoldsCardNamed extends WhoHoldsEvent {
  const WhoHoldsCardNamed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.guesserId,
    required this.participantId,
    required this.cardNo,
    required this.entityName,
    required this.openTiles,
    required this.points,
    required this.counts,
  });

  final int roundNo;
  final String guesserId;
  final String participantId;
  final int cardNo;
  final String entityName;
  final int openTiles;
  final int points;
  final Map<String, int> counts;
}

class WhoHoldsGuessMissed extends WhoHoldsEvent {
  const WhoHoldsGuessMissed({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.guesserId,
    required this.participantId,
    required this.cardNo,
  });

  final int roundNo;
  final String guesserId;
  final String participantId;
  final int cardNo;
}

class WhoHoldsCardSurvived extends WhoHoldsEvent {
  const WhoHoldsCardSurvived({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.cardNo,
    required this.entityName,
    required this.points,
    required this.counts,
  });

  final int roundNo;
  final String participantId;
  final int cardNo;
  final String entityName;
  final int points;
  final Map<String, int> counts;
}

class WhoHoldsStarEarned extends WhoHoldsEvent {
  const WhoHoldsStarEarned({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    required this.stars,
    required this.counts,
  });

  final int roundNo;
  final String participantId;
  final int stars;
  final Map<String, int> counts;
}

class WhoHoldsPlayerLeft extends WhoHoldsEvent {
  const WhoHoldsPlayerLeft({
    required super.serverTime,
    required super.battleId,
    required super.seq,
    required this.roundNo,
    required this.participantId,
    this.cardNo,
    this.entityName,
  });

  final int roundNo;
  final String participantId;
  final int? cardNo;
  final String? entityName;
}
