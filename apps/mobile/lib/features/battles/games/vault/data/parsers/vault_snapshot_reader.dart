import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/vault/domain/models/vault_round.dart';

VaultRound readVaultSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final tries = round.readOptionalObject('tries');
  return VaultRound(
    roundNo: round.readInt('roundNo'),
    questions: round.readStringList('questions'),
    slotCount: round.readInt('slotCount'),
    roundDeadlineAt: round.readTimestamp('roundDeadlineAt'),
    leakedAnswers: [
      if (round.json.containsKey('leaked'))
        for (final leak in round.readObjectList('leaked'))
          VaultLeakedAnswer(
            position: leak.readInt('position'),
            answer: leak.readInt('answer'),
          ),
    ],
    triesByParticipant: {
      if (tries != null)
        for (final participantId in tries.json.keys)
          participantId.toString(): tries.readInt(participantId.toString()),
    },
    yourLockedUntil: round.readOptionalTimestamp('lockedUntil'),
    nextLeakAt: round.readOptionalTimestamp('nextLeakAt'),
  );
}
