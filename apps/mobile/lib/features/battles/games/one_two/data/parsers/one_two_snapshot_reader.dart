import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';

/// The server sends only the round number and the seed before the rally starts; the rest after.
OneTwoRound readOneTwoSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final seed = readEntityRef(round.readObject('seed'));
  final hasStarted = round.json.containsKey('chain');
  return OneTwoRound(
    roundNo: round.readInt('roundNo'),
    seed: seed,
    ball: round.json.containsKey('ball')
        ? readEntityRef(round.readObject('ball'))
        : seed,
    passerId: round.readOptionalString('passerId') ?? '',
    phase: switch (round.readOptionalString('phase')) {
      'ANSWERING' => OneTwoPhase.answering,
      'CLOSED' => OneTwoPhase.closed,
      _ => OneTwoPhase.picking,
    },
    offer: hasStarted ? round.readStringList('offer') : const [],
    passType: round.readOptionalString('passType'),
    deadline: round.readOptionalTimestamp('deadline'),
    chain: [
      if (hasStarted)
        for (final link in round.readObjectList('chain'))
          OneTwoReturn(
            entity: readEntityRef(link.readObject('entity')),
            passType: link.readString('passType'),
            returnedBy: link.readString('returnedBy'),
            evidence: link.readString('evidence'),
          ),
    ],
    burned: [
      if (hasStarted)
        for (final name in round.readObjectList('burned')) readEntityRef(name),
    ],
  );
}
