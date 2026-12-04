import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_summary.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';

/// Reads `round:result.reveal` (and snapshot `reveal`) for `WHO_HOLDS` (`WEBSOCKET.md` §4.3).
WhoHoldsEndSummary readWhoHoldsEndSummary(
  Map<String, Object?> json, {
  String? endReason,
}) {
  final reveal = JsonObjectReader(json, 'whoHolds.reveal');
  final fastest = reveal.readOptionalObject('fastestCatch');
  return WhoHoldsEndSummary(
    endReason: endReason,
    cards: [
      if (reveal.json.containsKey('cards'))
        for (final card in reveal.readObjectList('cards'))
          WhoHoldsRevealedCard(
            participantId: card.readString('participantId'),
            cardNo: card.readInt('cardNo'),
            entityName: card.readObject('entity').readString('name'),
            shown: readWhoHoldsCondition(card.readObject('shown')),
            hidden: readWhoHoldsCondition(card.readObject('hidden')),
          ),
    ],
    players: [
      if (reveal.json.containsKey('players'))
        for (final player in reveal.readObjectList('players'))
          WhoHoldsPlayerSummary(
            participantId: player.readString('participantId'),
            stars: player.readInt('stars'),
            points: player.readInt('points'),
            named: player.readInt('named'),
            survived: player.readInt('survived'),
          ),
    ],
    fastestCatch: fastest == null
        ? null
        : WhoHoldsFastestCatch(
            guesserId: fastest.readString('guesserId'),
            participantId: fastest.readString('participantId'),
            entityName: fastest.readObject('entity').readString('name'),
            openTiles: fastest.readInt('openTiles'),
          ),
  );
}

WhoHoldsCondition readWhoHoldsCondition(JsonObjectReader json) =>
    WhoHoldsCondition(
      id: json.readString('id'),
      kind: json.readString('kind'),
      label: json.readString('label'),
    );
