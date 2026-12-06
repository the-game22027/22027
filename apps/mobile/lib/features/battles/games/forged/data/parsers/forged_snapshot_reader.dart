import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/forged/data/parsers/forged_parser.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card_reader.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';

/// `currentRound` of a `battle:snapshot` (`WEBSOCKET.md` §4.3): the phase, the deadlines, your
/// tools, the card you forge and your own forge, the card forged for you, your lens answer and
/// whether you gave your verdict. Never anything about your rival's forge.
ForgedRound readForgedSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final tools = round.readOptionalObject('toolsLeft');
  return ForgedRound(
    roundNo: round.readInt('roundNo'),
    phase: findForgedPhaseByCode(round.readString('phase')),
    cleanBluffsLeft: tools?.readOptionalInt('cleanBluff') ?? 0,
    lensesLeft: tools?.readOptionalInt('lens') ?? 0,
    pointValues: readForgedPointValues(round.readOptionalObject('pointValues')),
    forgeCard: readOptionalForgedCard(round, 'forgeCard'),
    forgeableSlotIds: round.json.containsKey('forgeableSlotIds')
        ? round.readStringList('forgeableSlotIds')
        : const [],
    forgeDeadlineAt: round.readOptionalTimestamp('forgeDeadlineAt'),
    myForge: _readMyForge(round.readOptionalObject('myForge')),
    investigateCard: readOptionalForgedCard(round, 'investigateCard'),
    investigateDeadlineAt: round.readOptionalTimestamp('investigateDeadlineAt'),
    lens: switch (round.readOptionalString('lens')) {
      final code? => findForgedPartByCode(code),
      null => null,
    },
    myVerdict: switch (round
        .readOptionalObject('myVerdict')
        ?.readString('kind')) {
      'ACCUSE' => ForgedVerdictKind.accuse,
      'CLEAN' => ForgedVerdictKind.clean,
      _ => null,
    },
    doneParticipantIds: round.json.containsKey('doneParticipantIds')
        ? round.readStringList('doneParticipantIds').toSet()
        : const {},
  );
}

ForgedMyForge? _readMyForge(JsonObjectReader? forge) {
  if (forge == null) return null;
  if (forge.readOptionalBool('clean') ?? false) {
    return const ForgedMyForge.clean();
  }
  return ForgedMyForge.lie(
    slotId: forge.readString('slotId'),
    part: findForgedPartByCode(forge.readString('part')),
    lie: readEntityRef(forge.readObject('lie')),
  );
}
