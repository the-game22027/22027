import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/data/parsers/battle_event_parser.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/forged/data/parsers/forged_snapshot_reader.dart';
import 'package:the_game/features/battles/games/forged/domain/events/forged_events.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';

import '../../support/battle_fixtures.dart';
import 'forged_payloads.dart';

void main() {
  T parse<T>(String type, Map<String, Object?> data) =>
      parseBattleServerEvent(type, battleEnvelope(type, 3, data)) as T;

  test('FORGED is a known game type', () {
    expect(findGameTypeByCode('FORGED'), GameType.forged);
    expect(convertGameTypeToCode(GameType.forged), 'FORGED');
  });

  test('round:start reads your tools and what each verdict is worth', () {
    final started = parse<ForgedRoundStarted>(
      'round:start',
      forgedRoundStart(),
    );
    expect(started.cleanBluffsLeft, 1);
    expect(started.lensesLeft, 1);
    expect(started.pointValues.foundAndNamed, 3);
    expect(started.pointValues.fooled, 2);
  });

  test('forged:forge reads the whole card with its slot ids', () {
    final opened = parse<ForgedForgeOpened>('forged:forge', forgedForge());
    final card = opened.card;
    expect(card.title, 'نهائي دوري أبطال أوروبا 2018-19');
    expect((card.homeGoals, card.awayGoals), (0, 2));
    expect(card.goals[0].isPenalty, isTrue);
    expect(card.goals[1].assist?.name, 'روبرتسون');
    expect(card.goals[1].assistSlotId, 'G1A');
    expect(card.homeLineup.starters, hasLength(11));
    expect(card.homeLineup.starters[4].isCaptain, isTrue);
    expect(card.findNameOfSlot('HC')?.name, 'tot 4');
    expect(card.findNameOfSlot('A3')?.name, 'liv 3');
    expect(card.findNameOfSlot('G1S')?.name, 'أوريجي');
    expect(opened.forgeableSlotIds, contains('HC'));
    expect(opened.forgeDeadlineAt, DateTime.utc(2026, 12, 5, 12, 0, 25));
  });

  test(
    'forged:progress says who is done, forged:investigate brings your card',
    () {
      final progress = parse<ForgedProgressed>(
        'forged:progress',
        forgedProgress('FORGE', ['p-bot']),
      );
      expect(progress.phase, ForgedPhase.forge);
      expect(progress.doneParticipantIds, {'p-bot'});
      final investigate = parse<ForgedInvestigateOpened>(
        'forged:investigate',
        forgedInvestigate(),
      );
      expect(investigate.card.findNameOfSlot('G1S')?.name, 'هندرسون');
    },
  );

  test('a snapshot restores your forge, your card and your verdict', () {
    final round = readForgedSnapshotRound(
      JsonObjectReader({
        'roundNo': 2,
        'phase': 'INVESTIGATE',
        'toolsLeft': {'cleanBluff': 0, 'lens': 1},
        'pointValues': forgedRoundStart()['pointValues'],
        'forgeCard': forgedCard(),
        'forgeableSlotIds': ['H1'],
        'myForge': {
          'slotId': 'H1',
          'part': 'LINEUP',
          'lie': forgedRef('tot-bench', 'tot bench'),
        },
        'investigateCard': forgedCard(origi: 'هندرسون'),
        'lens': 'GOALS',
        'myVerdict': {'kind': 'CLEAN'},
        'doneParticipantIds': ['p-you'],
      }, 'snapshot'),
      null,
      const RoundContext(
        youParticipantId: 'p-you',
        participantIds: ['p-you', 'p-bot'],
        activeParticipantIds: ['p-you', 'p-bot'],
      ),
    );
    expect(round.phase, ForgedPhase.investigate);
    expect(round.cleanBluffsLeft, 0);
    expect(round.myForge?.slotId, 'H1');
    expect(round.myForge?.part, ForgedPart.lineup);
    expect(round.investigateCard?.findNameOfSlot('G1S')?.name, 'هندرسون');
    expect(round.lens, ForgedPart.goals);
    expect(round.myVerdict, ForgedVerdictKind.clean);
  });
}
