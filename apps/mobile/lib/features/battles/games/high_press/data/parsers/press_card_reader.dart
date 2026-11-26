import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';

PressCardGroup findPressCardGroupByCode(String code) => switch (code) {
  'ORIGIN' => PressCardGroup.origin,
  'POSITION' => PressCardGroup.position,
  'ERA' => PressCardGroup.era,
  'CLUB' => PressCardGroup.club,
  'LEAGUE' => PressCardGroup.league,
  'HONOUR' => PressCardGroup.honour,
  _ => PressCardGroup.unknown,
};

PressProofKind findPressProofKindByCode(String code) =>
    code == 'CLAIM' ? PressProofKind.claim : PressProofKind.challenge;

PressCard readPressCard(JsonObjectReader card) => PressCard(
  cardId: card.readString('cardId'),
  group: findPressCardGroupByCode(card.readString('group')),
  label: card.readString('label'),
);

/// The cards dealt to the player on turn; absent from everyone else's copy (`08` §20.3).
List<PressCard> readDealtPressCards(JsonObjectReader data) =>
    data.json.containsKey('cards')
    ? [for (final card in data.readObjectList('cards')) readPressCard(card)]
    : const [];
