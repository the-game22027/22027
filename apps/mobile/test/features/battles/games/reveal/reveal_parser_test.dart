import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/features/battles/engine/data/parsers/battle_event_parser.dart';
import 'package:the_game/features/battles/games/reveal/domain/events/reveal_events.dart';

import '../../support/battle_fixtures.dart';

void main() {
  test('round:wrong reads an entity answer, a number, or none', () {
    WrongAnswerGiven parse(Map<String, Object?> extra) =>
        parseBattleServerEvent(
              'round:wrong',
              battleEnvelope('round:wrong', 7, {
                'roundNo': 1,
                'participantId': 'p-bot',
                'timedOut': false,
                ...extra,
              }),
            )
            as WrongAnswerGiven;

    expect(
      parse({
        'answer': {'entityId': 'e-1', 'name': 'Nani'},
      }).answer?.entity?.name,
      'Nani',
    );
    expect(
      parse({
        'answer': {'number': 2010},
      }).answer?.number,
      2010,
    );
    expect(
      parse({
        'answer': {'text': 'ابو تريكة'},
      }).answer?.displayLabel,
      'ابو تريكة',
    );
    expect(parse({}).answer, isNull);
  });
}
