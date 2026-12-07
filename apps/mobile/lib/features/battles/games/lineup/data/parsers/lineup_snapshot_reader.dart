import 'package:the_game/core/json/entity_ref_reader.dart';
import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/features/battles/engine/domain/models/current_round.dart';
import 'package:the_game/features/battles/engine/domain/models/round_context.dart';
import 'package:the_game/features/battles/games/lineup/data/parsers/lineup_parser.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_point_values.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_teams.dart';

LineupRound readLineupSnapshotRound(
  JsonObjectReader round,
  CurrentRound? previous,
  RoundContext context,
) {
  final fake = round.readOptionalObject('fake');
  return LineupRound(
    roundNo: round.readInt('roundNo'),
    title: round.readString('title'),
    teams: readLineupTeams(round),
    slots: [
      for (final slot in round.readObjectList('slots'))
        switch (slot.readOptionalObject('placed')) {
          final placed? => LineupSlotView(
            spec: readLineupSlots([slot]).single,
            placed: readEntityRef(placed.readObject('player')),
            placedBy: placed.readOptionalString('participantId'),
          ),
          null => LineupSlotView(spec: readLineupSlots([slot]).single),
        },
    ],
    shown: [
      for (final name in round.readObjectList('shown')) readEntityRef(name),
    ],
    pointValues: LineupPointValues.fromJson(round.readObject('pointValues')),
    pointsByParticipant: readIntMap(round.readObject('points')),
    roundDeadlineAt: round.readTimestamp('roundDeadlineAt'),
    hintsAt: round.readOptionalTimestamp('hintsAt'),
    letters: round.json.containsKey('hints')
        ? readLineupLetters(round.readObjectList('hints'))
        : const {},
    fake: fake == null ? null : readEntityRef(fake.readObject('player')),
    fakeUnmaskedBy: fake?.readOptionalString('unmaskedBy'),
    yourLockedUntil: round.readOptionalTimestamp('lockedUntil'),
    hasUsedYourAccusation: round.readOptionalBool('accusationUsed') ?? false,
  );
}
