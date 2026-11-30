import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/exclusive/data/parsers/exclusive_readers.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_parts.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_round.dart';

/// `currentRound` of a `battle:snapshot` (`08` §23.5): the phase, the captain, the three lists
/// or the picked list (the `exclusive:picked` fields), everyone's `progress`, only your own
/// `entries` as typed, and during the reveal hold the whole `reveal`.
// TODO(neon): the exact snapshot field names are not in WEBSOCKET.md yet; these follow the
// events. Check them against the backend when the EXCLUSIVE runner is merged.
ExclusiveRound readExclusiveSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final reveal = round.readOptionalObject('reveal');
  final hasPickedList = round.json.containsKey('writeDeadlineAt');
  return ExclusiveRound(
    roundNo: round.readInt('roundNo'),
    captainId: round.readString('captainId'),
    order: round.readStringList('order'),
    lists: [
      if (round.json.containsKey('lists'))
        ...readExclusiveListOptions(round.readObjectList('lists')),
    ],
    pickDeadlineAt: round.readOptionalTimestamp('pickDeadlineAt'),
    phase: switch (round.readString('phase')) {
      'WRITING' => ExclusivePhase.writing,
      'REVEALING' => ExclusivePhase.revealing,
      _ => ExclusivePhase.picking,
    },
    picked: hasPickedList ? readExclusivePickedList(round) : null,
    progressByParticipant: {
      if (round.json.containsKey('progress'))
        for (final progress in round.readObjectList('progress'))
          progress.readString('participantId'): readExclusiveProgress(progress),
    },
    entries: [
      if (round.json.containsKey('entries'))
        ...readExclusiveEntries(round.readObjectList('entries')),
    ],
    reveal: reveal == null ? null : readExclusiveReveal(reveal.json),
  );
}
